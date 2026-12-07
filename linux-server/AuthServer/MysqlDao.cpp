#include "MysqlDao.h"
#include "MysqlManager.h"
#include "crypto/BCryptHasher.h"
MysqlDao::MysqlDao()
{
    pool_ = std::make_unique<MysqlConnPool>();
}
MysqlDao::~MysqlDao()
{
}

int MysqlDao::registerUser(const std::string& name,
                           const std::string& email,
                           const std::string& password)
{
    std::unique_ptr<SqlConnection> conn = pool_->getConnection();
    if (conn == nullptr) {
        std::cout << "mysqlConn is nullptr, register failed." << std::endl;
        return ERROR_REGISTER;
    }

    // 先声明归还连接（后执行），再声明恢复 autocommit（先执行）
    Defer deferReturn([this, &conn]() {
        pool_->returnConnection(std::move(conn));
    });
    Defer deferAutoCommit([&conn]() {
        try {
            if (conn && conn->con_) {
                conn->con_->setAutoCommit(true);
            }
        } catch (...) {}
    });

    try {
        // 1. 开启事务
        conn->con_->setAutoCommit(false);

        // 2. 检查用户名是否已存在
        {
            std::unique_ptr<sql::PreparedStatement> pstmt(
                conn->con_->prepareStatement(
                    "SELECT COUNT(*) FROM `user` WHERE `name` = ?"));
            pstmt->setString(1, name);
            std::unique_ptr<sql::ResultSet> res(pstmt->executeQuery());
            if (!res->next()) {
                conn->con_->rollback();
                std::cerr << "registerUser: name check returned no row" << std::endl;
                return ERROR_REGISTER;
            }
            if (res->getInt(1) > 0) {
                conn->con_->rollback();
                std::cout << "注册失败: 用户名已存在, name=" << name << std::endl;
                return ERROR_NAME_EXIST;
            }
        }

        // 3. 检查邮箱是否已存在
        {
            std::unique_ptr<sql::PreparedStatement> pstmt(
                conn->con_->prepareStatement(
                    "SELECT COUNT(*) FROM `user` WHERE `email` = ?"));
            pstmt->setString(1, email);
            std::unique_ptr<sql::ResultSet> res(pstmt->executeQuery());
            if (!res->next()) {
                conn->con_->rollback();
                std::cerr << "registerUser: email check returned no row" << std::endl;
                return ERROR_REGISTER;
            }
            if (res->getInt(1) > 0) {
                conn->con_->rollback();
                std::cout << "注册失败: 邮箱已存在, email=" << email << std::endl;
                return ERROR_EMAIL_EXIST;
            }
        }

        // 4. 分配新 uid：UPDATE userid 自增，再用 LAST_INSERT_ID 取回本次自增后的值
        //    用 LAST_INSERT_ID(id+1) 是 MySQL 经典写法，连接级安全，避免并发下二次 SELECT 拿到别人的值
        {
            std::unique_ptr<sql::PreparedStatement> pstmt(
                conn->con_->prepareStatement(
                    "UPDATE `userid` SET `id` = LAST_INSERT_ID(`id` + 1)"));
            int affected = pstmt->executeUpdate();
            if (affected == 0) {
                conn->con_->rollback();
                std::cerr << "注册失败: userid 表为空或未初始化，无法分配 uid" << std::endl;
                return ERROR_REGISTER;
            }
        }

        int newId = 0;
        {
            std::unique_ptr<sql::PreparedStatement> pstmt(
                conn->con_->prepareStatement("SELECT LAST_INSERT_ID()"));
            std::unique_ptr<sql::ResultSet> res(pstmt->executeQuery());
            if (!res->next()) {
                conn->con_->rollback();
                std::cerr << "注册失败: 无法获取 LAST_INSERT_ID" << std::endl;
                return ERROR_REGISTER;
            }
            newId = res->getInt(1);
            if (newId <= 0) {
                conn->con_->rollback();
                std::cerr << "注册失败: 非法 uid=" << newId << std::endl;
                return ERROR_REGISTER;
            }
        }

        // 5. 插入用户
        //    注意：password 这里按原样入库。如果上层还没做哈希，建议在这里或上层先 bcrypt 哈希，
        //    不要把明文密码直接写库。
        {
            std::unique_ptr<sql::PreparedStatement> pstmt(
                conn->con_->prepareStatement(
                    "INSERT INTO `user` (`uid`, `name`, `email`, `password`) "
                    "VALUES (?, ?, ?, ?)"));
            pstmt->setInt(1, newId);
            pstmt->setString(2, name);
            pstmt->setString(3, email);
            pstmt->setString(4, password);
            int rows = pstmt->executeUpdate();
            if (rows != 1) {
                conn->con_->rollback();
                std::cerr << "注册失败: INSERT 影响行数异常 rows=" << rows << std::endl;
                return ERROR_REGISTER;
            }
        }

        // 6. 提交事务
        conn->con_->commit();
        // autocommit 由 deferAutoCommit 统一恢复，这里不用手动 setAutoCommit(true)

        // 7. 提交成功后再更新布隆过滤器（放事务外，避免事务回滚但 Bloom 已写入的不一致）
        std::cout << "注册成功, uid: " << newId << std::endl;
        auto bloomBf = MysqlManager::getInstance()->getBloomFilter();
        if (bloomBf) {
            bloomBf->add((uint64_t)newId);
            bloomBf->add(name);
            bloomBf->saveToRedis("bloom:user_search");
        }
        return SUCCESS;
    }
    catch (sql::SQLException& e) {
        try {
            conn->con_->rollback();
        } catch (...) {}
        std::cerr << "SQLException: " << e.what()
                  << " (MySQL error code: " << e.getErrorCode()
                  << ", SQLState: " << e.getSQLState() << ")" << std::endl;
        return ERROR_REGISTER;
    }
}

int MysqlDao::userLogin(std::string name, std::string password, std::shared_ptr<UserInfo> userInfo)
{
    std::cout << "[userLogin] mysqlPool.size() = " << pool_->size() << std::endl;
    std::unique_ptr<SqlConnection> conn = pool_->getConnection();
    if (conn == nullptr) {
        std::cout << "mysqlConn is nullptr, register failed.\n";
        return ERROR_LOGIN;
    }
    Defer defer([this, &conn]() {
        pool_->returnConnection(std::move(conn));
        });
    try {
        std::unique_ptr < sql::PreparedStatement > stmt(conn->con_->prepareStatement("select * from user where name = ?"));
        stmt->setString(1, name);
        std::unique_ptr<sql::ResultSet> res(
            stmt->executeQuery()
        );
        while (res->next()) {
            int uid = res->getInt("uid");
            std::string name_ = res->getString("name");
            std::string email = res->getString("email");
            std::string password_ = res->getString("password");
            std::string desc_ = res->getString("desc");
            std::string icon_ = res->getString("icon");
            int sex_ = res->getInt("sex");
            std::string nick_ = res->getString("nick");
            double balance_ = res->getDouble("balance");
            std::cout << "name=" << name_ << std::endl;
            if (name == name_ && BCryptHasher::verifyPassword(password, password_)) {
                std::cout << "User(" << name << ") login success.\n";
                userInfo->uid_ = uid;
                userInfo->name_ = name;
                userInfo->email_ = email;
                userInfo->pwd_ = password_;
                userInfo->desc_ = desc_;
                userInfo->icon_ = icon_;
                userInfo->sex_ = sex_;
                userInfo->nick_ = nick_;
                userInfo->balance_ = balance_;
                return SUCCESS;
            }
            std::cout << "User(" << name << ") password error." << std::endl;
            return ERROR_PASSWORD;
        }
        std::cout << "User(" << name << ") not exists." << std::endl;
        return ERROR_USER_NOT_EXIST;
    }
    catch (sql::SQLException& e) {
        std::cout << "===============================\n";
        std::cerr << "SQLException: " << e.what();
        std::cerr << " (MySQL error code: " << e.getErrorCode();
        std::cerr << ", SQLState: " << e.getSQLState() << " )" << std::endl;
        return ERROR_LOGIN;
    }
}

std::string MysqlDao::getLastLoginIp(int uid)
{
	std::unique_ptr<SqlConnection> conn = pool_->getConnection();
	if (conn == nullptr) return "";
	Defer defer([this, &conn]() { pool_->returnConnection(std::move(conn)); });
	try {
		std::unique_ptr<sql::PreparedStatement> stmt(
			conn->con_->prepareStatement("SELECT last_login_ip FROM user WHERE uid = ?"));
		stmt->setInt(1, uid);
		std::unique_ptr<sql::ResultSet> res(stmt->executeQuery());
		if (res->next()) return res->getString("last_login_ip");
	}
	catch (sql::SQLException& e) {
		std::cerr << "[getLastLoginIp] error: " << e.what() << std::endl;
	}
	return "";
}

void MysqlDao::updateLastLoginIp(int uid, const std::string& ip)
{
	std::unique_ptr<SqlConnection> conn = pool_->getConnection();
	if (conn == nullptr) return;
	Defer defer([this, &conn]() { pool_->returnConnection(std::move(conn)); });
	try {
		std::unique_ptr<sql::PreparedStatement> stmt(
			conn->con_->prepareStatement("UPDATE user SET last_login_ip = ? WHERE uid = ?"));
		stmt->setString(1, ip);
		stmt->setInt(2, uid);
		stmt->execute();
	}
	catch (sql::SQLException& e) {
		std::cerr << "[updateLastLoginIp] error: " << e.what() << std::endl;
	}
}
