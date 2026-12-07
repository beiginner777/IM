#!/bin/bash
# 关闭 docker-start.sh 启动的基础设施容器（MySQL/Redis/Nginx/监控）
# 对应 docker-start.sh 的反向操作；只 stop 不 rm，之后可 docker-start.sh 再 docker start 复用
# 用法: sh docker-stop.sh

echo "=========================================="
echo "  停止 Docker 基础设施容器"
echo "=========================================="

# 按依赖逆序停止
CONTAINERS="grafana prometheus nginx sentinel-1 sentinel-2 sentinel-3 redis-slave-1 redis-slave-2 redis-master mysql-slave mysql-master"
for c in $CONTAINERS; do
    if docker ps --format "{{.Names}}" | grep -qx "$c"; then
        docker stop "$c" > /dev/null 2>&1
        echo "  已停止 $c"
    else
        echo "  $c 未运行"
    fi
done

echo ""
echo "查看剩余容器: docker ps"
