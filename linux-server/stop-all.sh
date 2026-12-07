#!/bin/bash
# 关闭所有 C++ 服务进程（裸机部署，不动 Docker 容器）
# 用法: sh stop-all.sh

echo "=========================================="
echo "  停止所有 C++ 服务"
echo "=========================================="

SERVICES="AuthServer StatusServer ChatServer1 ChatServer2 ResourceServer SeckillServer"
for svc in $SERVICES; do
    if pgrep -x "$svc" > /dev/null 2>&1; then
        pkill -x "$svc"
        echo "  已停止 $svc"
    else
        echo "  $svc 未运行"
    fi
done

echo ""
echo "查看剩余进程: ps aux | grep -E \"bin/.*Server\""
