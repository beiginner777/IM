#!/bin/bash
# Docker 基础设施启动脚本 —— 裸机部署（C++ 服务跑宿主机，Docker 只跑基础设施）
# 用法: sh docker-start.sh（在 linux-server/ 目录下执行）
# 启动: MySQL 主从(2) + Redis 主从(3) + Redis 哨兵(3) + Nginx(1) + 监控(Prometheus/Grafana)

set -e

# 切到脚本所在目录（linux-server/），保证相对路径正确
cd "$(dirname "$0")"

# ---------- 前置检查：TLS 证书 ----------
if [ ! -f docker/certs/server.crt ]; then
    echo "错误：TLS 证书未生成。未找到 $(pwd)/docker/certs/server.crt" >&2
    echo "请先执行: cd $(pwd)/docker && bash gen_certs.sh [公网IP]" >&2
    exit 1
fi

# ---------- 网络：容器间通过服务名（redis-master 等）互访 ----------
docker network create im-net 2>/dev/null || true

# ==================== MySQL 主从 ====================
echo "=== 启动 MySQL 主从 ==="

# master (宿主机 3307) —— 挂 master.cnf + dump.sql 首次初始化
docker start mysql-master 2>/dev/null || docker run -d --restart=always --name mysql-master --network im-net \
  -p 3307:3306 \
  -e MYSQL_ROOT_PASSWORD=123456 \
  -e MYSQL_DATABASE=JerryChat \
  -v $(pwd)/MySQL/master.cnf:/etc/mysql/conf.d/master.cnf:ro \
  -v $(pwd)/MySQL/dump.sql:/docker-entrypoint-initdb.d/dump.sql:ro \
  -v $(pwd)/MySQL/migrate_shard.sql:/docker-entrypoint-initdb.d/migrate_shard.sql:ro \
  mysql:8.0 --default-authentication-plugin=mysql_native_password

# slave (宿主机 3308) —— 只挂 slave.cnf，不挂 dump.sql（数据靠 binlog 复制，避免"No database selected"报错）
docker start mysql-slave 2>/dev/null || docker run -d --restart=always --name mysql-slave --network im-net \
  -p 3308:3306 \
  -e MYSQL_ROOT_PASSWORD=123456 \
  -v $(pwd)/MySQL/slave.cnf:/etc/mysql/conf.d/slave.cnf:ro \
  mysql:8.0 --default-authentication-plugin=mysql_native_password

# ==================== Redis 主从 ====================
echo "=== 启动 Redis 主从 ==="

docker start redis-master 2>/dev/null || docker run -d --restart=always --name redis-master --network im-net \
  -p 6380:6379 \
  -v $(pwd)/Redis/sentinel/redis-master.conf:/usr/local/etc/redis/redis.conf:ro \
  redis:7-alpine redis-server /usr/local/etc/redis/redis.conf

docker start redis-slave-1 2>/dev/null || docker run -d --restart=always --name redis-slave-1 --network im-net \
  -p 6381:6379 \
  -v $(pwd)/Redis/sentinel/redis-slave.conf:/usr/local/etc/redis/redis.conf:ro \
  redis:7-alpine redis-server /usr/local/etc/redis/redis.conf --slaveof redis-master 6379 --masterauth 123456

docker start redis-slave-2 2>/dev/null || docker run -d --restart=always --name redis-slave-2 --network im-net \
  -p 6382:6379 \
  -v $(pwd)/Redis/sentinel/redis-slave.conf:/usr/local/etc/redis/redis.conf:ro \
  redis:7-alpine redis-server /usr/local/etc/redis/redis.conf --slaveof redis-master 6379 --masterauth 123456

# ==================== Redis 哨兵 ====================
echo "=== 启动 Redis 哨兵 ==="

docker start sentinel-1 2>/dev/null || docker run -d --restart=always --name sentinel-1 --network im-net \
  -p 26379:26379 \
  -v $(pwd)/Redis/sentinel/sentinel-1.conf:/usr/local/etc/redis/sentinel.conf \
  redis:7-alpine redis-sentinel /usr/local/etc/redis/sentinel.conf

docker start sentinel-2 2>/dev/null || docker run -d --restart=always --name sentinel-2 --network im-net \
  -p 26380:26379 \
  -v $(pwd)/Redis/sentinel/sentinel-2.conf:/usr/local/etc/redis/sentinel.conf \
  redis:7-alpine redis-sentinel /usr/local/etc/redis/sentinel.conf

docker start sentinel-3 2>/dev/null || docker run -d --restart=always --name sentinel-3 --network im-net \
  -p 26381:26379 \
  -v $(pwd)/Redis/sentinel/sentinel-3.conf:/usr/local/etc/redis/sentinel.conf \
  redis:7-alpine redis-sentinel /usr/local/etc/redis/sentinel.conf

# ==================== Nginx（host 网络，代理宿主机 C++ 服务） ====================
echo "=== 启动 Nginx ==="

docker start nginx 2>/dev/null || docker run -d --restart=always --name nginx \
  --network host \
  -v $(pwd)/docker/nginx.host.conf:/etc/nginx/conf.d/default.conf:ro \
  -v $(pwd)/docker/certs:/etc/nginx/certs:ro \
  -v $(pwd)/../client/React/dist:/usr/share/nginx/html:ro \
  nginx:alpine

# ==================== 监控（Prometheus + Grafana，host 网络抓宿主机 /metrics）====================
echo "=== 启动 Prometheus ==="
docker start prometheus 2>/dev/null || docker run -d --restart=always --name prometheus --network host -v $(pwd)/docker/prometheus.yml:/etc/prometheus/prometheus.yml:ro prom/prometheus --config.file=/etc/prometheus/prometheus.yml --web.listen-address=:19090

echo "=== 启动 Grafana ==="
docker start grafana 2>/dev/null || docker run -d --restart=always --name grafana --network host -e GF_SECURITY_ADMIN_PASSWORD=admin -v $(pwd)/docker/grafana/provisioning:/etc/grafana/provisioning:ro -v $(pwd)/docker/grafana/dashboards:/var/lib/grafana/dashboards:ro grafana/grafana

# ==================== 等待就绪 ====================
echo "=== 等待 MySQL master 就绪 ==="
for i in $(seq 1 30); do
  if docker exec mysql-master mysqladmin ping -uroot -p123456 2>/dev/null | grep -q alive; then
    echo "MySQL master 已就绪"; break
  fi
  echo "  MySQL 启动中... ($i/30)"; sleep 2
done

echo "=== 配置 MySQL 主从复制 ==="
for i in $(seq 1 30); do
  if docker exec mysql-slave mysqladmin ping -uroot -p123456 2>/dev/null | grep -q alive; then
    echo "MySQL slave 已就绪"; break
  fi
  echo "  MySQL slave 启动中... ($i/30)"; sleep 2
done

# master 创建复制账号（IF NOT EXISTS 保证可重复执行）
docker exec mysql-master mysql -uroot -p123456 -e \
    "CREATE USER IF NOT EXISTS 'repl'@'%' IDENTIFIED BY '123456'; \
     GRANT REPLICATION SLAVE ON *.* TO 'repl'@'%'; \
     FLUSH PRIVILEGES;"

# 从 master 导出（--master-data=2 记录 binlog 位置）
docker exec mysql-master mysqldump -uroot -p123456 \
    --databases JerryChat --single-transaction --master-data=2 --set-gtid-purged=OFF \
    > /tmp/im_master_dump.sql

MASTER_LOG_FILE=$(grep -oP "MASTER_LOG_FILE='\K[^']+" /tmp/im_master_dump.sql | head -1)
MASTER_LOG_POS=$(grep -oP "MASTER_LOG_POS=\K[0-9]+" /tmp/im_master_dump.sql | head -1)
if [ -z "$MASTER_LOG_FILE" ] || [ -z "$MASTER_LOG_POS" ]; then
    echo "错误：未能从 dump 提取 binlog 位置" >&2
    exit 1
fi
echo "master binlog: $MASTER_LOG_FILE @ $MASTER_LOG_POS"

# 导入 slave
docker exec -i mysql-slave mysql -uroot -p123456 < /tmp/im_master_dump.sql

# 建立主从关系（幂等，可重复执行）
docker exec mysql-slave mysql -uroot -p123456 -e \
    "STOP SLAVE; RESET SLAVE ALL; \
     CHANGE MASTER TO \
       MASTER_HOST='mysql-master', \
       MASTER_USER='repl', \
       MASTER_PASSWORD='123456', \
       MASTER_LOG_FILE='$MASTER_LOG_FILE', \
       MASTER_LOG_POS=$MASTER_LOG_POS; \
     START SLAVE;"

echo "MySQL 主从复制状态："
docker exec mysql-slave mysql -uroot -p123456 -e "SHOW SLAVE STATUS\G" \
    | grep -E "Slave_IO_Running|Slave_SQL_Running|Seconds_Behind_Master" || true

echo "=== 等待 Redis master 就绪 ==="
for i in $(seq 1 15); do
  if docker exec redis-master redis-cli -a 123456 ping 2>/dev/null | grep -q PONG; then
    echo "Redis master 已就绪"; break
  fi
  echo "  Redis 启动中... ($i/15)"; sleep 1
done

echo ""
echo "=== 容器状态 ==="
docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"

echo ""
echo "=== 提示 ==="
echo "MySQL 主从复制已自动配置（CHANGE MASTER TO + START SLAVE）"
echo "验证哨兵:  docker exec sentinel-1 redis-cli -p 26379 SENTINEL master mymaster"
echo "验证主从:  docker exec redis-master redis-cli -a 123456 INFO replication | grep connected_slaves"
echo "改动配置后需先 docker rm 旧容器再重跑本脚本（docker start 不会应用新配置）"
