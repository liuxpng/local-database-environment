#!/bin/bash

# 重置本地数据库环境
# Reset Local Database Environment

set -e

echo "=================================="
echo "重置本地数据库环境"
echo "Reset Local Database Environment"
echo "=================================="

echo "警告：此操作将删除所有数据库数据！"
echo "Warning: This will delete all database data!"
echo ""
read -p "是否确定要重置所有数据？(yes/no): " -r

if [[ $REPLY != "yes" ]]; then
    echo "重置操作已取消"
    exit 0
fi

# 停止服务
echo "正在停止服务..."
docker-compose down

# 删除数据目录
echo "正在删除数据..."
rm -rf data/*
rm -rf logs/*

# 重新创建目录
echo "正在重新创建目录..."
mkdir -p data/{mysql,mongodb,redis,elasticsearch}
mkdir -p logs/{mysql,mongodb,redis,elasticsearch,kibana}

# 设置权限
echo "正在设置目录权限..."
sudo chown -R $USER:$USER data/ logs/ 2>/dev/null || true
chmod -R 755 data/
chmod -R 755 logs/

# 清理Docker镜像和卷（可选）
read -p "是否清理Docker镜像和卷？(y/N): " -n 1 -r
echo ""

if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo "正在清理Docker资源..."
    docker system prune -f
    docker volume prune -f
fi

echo ""
echo "=================================="
echo "重置完成！"
echo "=================================="
echo ""
echo "数据已清空，可以重新启动服务："
echo "  ./scripts/start.sh"
echo ""
echo "或者重新安装："
echo "  ./scripts/install.sh"