#!/bin/bash
# 删除所有 Docker 基础设施容器（含匿名数据卷）—— 用于重置 MySQL/Redis 数据
# 之后可重新执行 sh docker-start.sh 重新初始化
# 用法: sh docker-reset.sh

echo "=========================================="
echo "  删除 Docker 基础设施容器（重置数据）"
echo "=========================================="

CONTAINERS="grafana prometheus nginx sentinel-1 sentinel-2 sentinel-3 redis-slave-1 redis-slave-2 redis-master mysql-slave mysql-master"

for c in $CONTAINERS; do
    if docker ps -a --format "{{.Names}}" | grep -qx "$c"; then
        docker rm -f -v "$c" > /dev/null 2>&1
        echo "  已删除 $c（含数据卷）"
    else
        echo "  $c 不存在，跳过"
    fi
done

echo ""
echo "剩余容器:"
docker ps -a --format "table {{.Names}}\t{{.Status}}"
echo ""
echo "重置完成。重新启动: sh docker-start.sh"
