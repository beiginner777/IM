#ifndef HTTPCONNECTION_H
#define HTTPCONNECTION_H
#include "global.h"
class HttpConnection : public std::enable_shared_from_this<HttpConnection>
{
    friend class LogicSystem;
public:
    HttpConnection(tcp::socket&& sock, ssl::context& ctx);
    ~HttpConnection();
    ssl::stream<tcp::socket>& getSock() { return sock_; }
    void start();

    ssl::stream<tcp::socket> sock_;
    net::steady_timer deadline_;
private:
    void read_request();
    void check_deadline();

    void prase_request();
    void send_response();
    void clear();
    std::string uuid_;
    // 对方ip
    std::string remote_ip;
    // 对方端口
    unsigned short remote_port;
    // 接收缓冲区
    boost::beast::flat_buffer buffer_{ 8192 };
    http::request<http::dynamic_body> request_;
    http::response<http::dynamic_body> response_;
};
#endif
