#include "AuthServer.h"
#include "HttpConnection.h"
#include "ConfigManager.h"

AuthServer::AuthServer(boost::asio::io_context& ioc, unsigned int port)
    : ioc_(ioc)
    , acceptor_(ioc, tcp::endpoint(tcp::v4(), port))
    , ssl_ctx_(ssl::context::tls_server)
{
    auto cfg = ConfigManager::getInstance();
    ssl_ctx_.use_certificate_chain_file(cfg["SSL"]["Cert"]);
    ssl_ctx_.use_private_key_file(cfg["SSL"]["Key"], ssl::context::pem);
    ssl_ctx_.set_options(ssl::context::default_workarounds
        | ssl::context::no_sslv2
        | ssl::context::no_sslv3
        | ssl::context::no_tlsv1
        | ssl::context::no_tlsv1_1);
    std::cout << "AuthServer starts,listening on port: " << port << std::endl;
}
AuthServer::~AuthServer()
{
    acceptor_.close();
}

void AuthServer::start()
{
    boost::asio::io_context& ioc = AsioIOContextThreadPool::getInstance()->getIOContext();
    auto socket = std::make_shared<tcp::socket>(ioc);
    auto self = shared_from_this();
    acceptor_.async_accept(*socket, [self, socket](boost::system::error_code ec) {
        if (ec)
        {
            std::cout << __FILE__ << ":" << __LINE__ << ":" << __FUNCTION__ << std::endl;
            std::cout << "error code: " << ec.value() << " error message: " << ec.message() << std::endl;
            self->start();
            return;
        }
        auto conn = std::make_shared<HttpConnection>(std::move(*socket), self->ssl_ctx_);
        conn->start();
        std::cout << "new connection connected." << std::endl;
        self->start();
    });
}
