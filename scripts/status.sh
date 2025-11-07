#!/bin/bash

# 检查本地数据库环境状态
# Check Local Database Environment Status

echo "=================================="
echo "本地数据库环境状态"
echo "Local Database Environment Status"
echo "=================================="

# 加载环境文件
if [ -f ".env" ]; then
    set -a
    source .env
    set +a
else
    echo "警告：未找到.env配置文件"
fi

# 检查Docker Compose状态
echo ""
echo "Docker Compose 状态："
echo "==================="
if command -v docker-compose > /dev/null 2>&1; then
    docker-compose ps
else
    echo "未安装 Docker Compose"
fi

# 检查服务端口
echo ""
echo "服务端口检查："
echo "==============="

services=("MySQL" "MongoDB" "Redis" "Elasticsearch" "Kibana")
ports=("${MYSQL_PORT:-3306}" "${MONGODB_PORT:-27017}" "${REDIS_PORT:-6379}" "${ELASTICSEARCH_PORT:-9200}" "${KIBANA_PORT:-5601}")

for i in "${!services[@]}"; do
    service=${services[$i]}
    port=${ports[$i]}

    if lsof -i :$port > /dev/null 2>&1; then
        echo "✅ $service (端口 $port): 运行中"
    else
        echo "❌ $service (端口 $port): 未运行"
    fi
done

# 检查磁盘使用情况
echo ""
echo "数据目录使用情况："
echo "================"
if [ -d "data/mysql" ]; then
    echo "MySQL 数据：     $(du -sh data/mysql 2>/dev/null | cut -f1)"
fi
if [ -d "data/mongodb" ]; then
    echo "MongoDB 数据：   $(du -sh data/mongodb 2>/dev/null | cut -f1)"
fi
if [ -d "data/redis" ]; then
    echo "Redis 数据：     $(du -sh data/redis 2>/dev/null | cut -f1)"
fi
if [ -d "data/elasticsearch" ]; then
    echo "ES 数据：        $(du -sh data/elasticsearch 2>/dev/null | cut -f1)"
fi

# 检查日志文件大小
echo ""
echo "日志文件大小："
echo "============="
for service in mysql mongodb redis elasticsearch kibana; do
    if [ -d "logs/$service" ]; then
        size=$(du -sh logs/$service 2>/dev/null | cut -f1)
        echo "$service 日志：   $size"
    fi
done

# 检查容器资源使用
echo ""
echo "容器资源使用："
echo "=============="
if command -v docker > /dev/null 2>&1; then
    echo "容器统计信息："
    docker stats --no-stream --format "table {{.Container}}\t{{.CPUPerc}}\t{{.MemUsage}}\t{{.MemPerc}}" 2>/dev/null || echo "无法获取容器统计信息"
fi

# 显示访问信息
echo ""
echo "服务访问信息："
echo "=============="
echo "MySQL:        mysql://localhost:${MYSQL_PORT:-3306}"
echo "MongoDB:      mongodb://localhost:${MONGODB_PORT:-27017}"
echo "Redis:        redis://localhost:${REDIS_PORT:-6379}"
echo "Elasticsearch: http://localhost:${ELASTICSEARCH_PORT:-9200}"
echo "Kibana:       http://localhost:${KIBANA_PORT:-5601}"

echo ""
echo "=================================="
echo "状态检查完成"
echo "=================================="