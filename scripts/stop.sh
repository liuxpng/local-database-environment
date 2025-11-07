#!/bin/bash

# 停止本地数据库环境
# Stop Local Database Environment

set -e

echo "=================================="
echo "停止本地数据库环境"
echo "Stopping Local Database Environment"
echo "=================================="

# 检查是否正在运行
if ! docker-compose ps | grep -q "Up"; then
    echo "数据库服务当前未运行"
    exit 0
fi

# 停止服务
echo "正在停止数据库服务..."
docker-compose down

echo ""
echo "=================================="
echo "所有数据库服务已停止"
echo "=================================="
echo ""
echo "如需重新启动，请使用： ./scripts/start.sh"
echo "如需完全清理（包括数据），请使用： ./scripts/reset.sh"