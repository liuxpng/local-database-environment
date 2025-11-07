#!/bin/bash

# 启动本地数据库环境
# Start Local Database Environment

set -e

echo "=================================="
echo "启动本地数据库环境"
echo "Starting Local Database Environment"
echo "=================================="

# 检查环境文件
if [ ! -f ".env" ]; then
    echo "错误：未找到.env配置文件"
    echo "请确保在正确的目录中运行此脚本"
    exit 1
fi

# 加载环境变量
set -a
source .env
set +a

# 创建必要的目录（如果不存在）
echo "正在检查目录结构..."
mkdir -p ${MYSQL_DATA_DIR} ${MONGODB_DATA_DIR} ${REDIS_DATA_DIR} ${ELASTICSEARCH_DATA_DIR}
mkdir -p ${MYSQL_LOG_DIR} ${MONGODB_LOG_DIR} ${REDIS_LOG_DIR} ${ELASTICSEARCH_LOG_DIR} ${KIBANA_LOG_DIR}

# 设置目录权限
echo "正在设置目录权限..."
sudo chown -R $USER:$USER data/ logs/ 2>/dev/null || true
chmod -R 755 data/ logs/

# 检查端口是否被占用
echo "正在检查端口占用情况..."
ports=("${MYSQL_PORT}" "${MONGODB_PORT}" "${REDIS_PORT}" "${ELASTICSEARCH_PORT}" "${KIBANA_PORT}")
services=("MySQL" "MongoDB" "Redis" "Elasticsearch" "Kibana")

for i in "${!ports[@]}"; do
    port=${ports[$i]}
    service=${services[$i]}
    if lsof -i :$port > /dev/null 2>&1; then
        echo "警告：端口 $port 已被占用，这可能影响 $service 服务的启动"
    fi
done

# 启动服务
echo "正在启动数据库服务..."
docker-compose up -d

# 等待服务启动
echo ""
echo "正在等待服务启动..."
sleep 30

# 检查服务状态
echo ""
echo "检查服务状态..."

services=("mysql" "mongodb" "redis" "elasticsearch" "kibana")
service_names=("MySQL" "MongoDB" "Redis" "Elasticsearch" "Kibana")

for i in "${!services[@]}"; do
    service=${services[$i]}
    name=${service_names[$i]}
    if docker-compose ps | grep -q "local-$service.*Up"; then
        echo "✅ $name 服务已启动"
    else
        echo "❌ $name 服务启动失败"
    fi
done

echo ""
echo "=================================="
echo "服务访问信息："
echo "=================================="
echo "MySQL:        mysql://localhost:${MYSQL_PORT}"
echo "              用户/密码: root/${MYSQL_ROOT_PASSWORD}"
echo "              数据库: ${MYSQL_DATABASE}"
echo "MongoDB:      mongodb://localhost:${MONGODB_PORT}"
echo "              数据库: ${MONGODB_DATABASE}"
echo "Redis:        redis://localhost:${REDIS_PORT}"
echo "Elasticsearch: http://localhost:${ELASTICSEARCH_PORT}"
echo "Kibana:       http://localhost:${KIBANA_PORT}"
echo ""
echo "查看日志： docker-compose logs -f [service-name]"
echo "查看状态： ./scripts/status.sh"
echo "停止服务： ./scripts/stop.sh"
echo "重置数据： ./scripts/reset.sh"