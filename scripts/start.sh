#!/bin/bash

# 启动本地数据库环境
# Start Local Database Environment

set -euo pipefail

# 引入公共函数库
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/common.sh"

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}==================================${NC}"
echo -e "${BLUE}启动本地数据库环境${NC}"
echo -e "${BLUE}Starting Local Database Environment${NC}"
echo -e "${BLUE}==================================${NC}"

# 获取Docker Compose命令
DOCKER_COMPOSE_CMD=$(get_docker_compose_cmd)

# 检查Docker是否运行
if ! docker info >/dev/null 2>&1; then
    print_error "Docker 未运行，请先启动 Docker 服务"
    exit 1
fi

# 检查是否已经在运行
if $DOCKER_COMPOSE_CMD ps | grep -q "Up"; then
    print_warning "数据库服务已经在运行中"
    print_info "当前运行的服务："
    $DOCKER_COMPOSE_CMD ps
    exit 0
fi

# 检查.env文件是否存在
if [[ ! -f ".env" ]]; then
    print_error ".env 文件不存在，请检查配置"
    exit 1
fi

# 创建必要的目录
print_info "创建数据目录..."
mkdir -p data/mysql data/mongodb data/redis data/elasticsearch
mkdir -p logs/mysql logs/mongodb logs/redis logs/elasticsearch logs/kibana

# 检查端口是否被占用
print_info "检查端口占用情况..."
for port in 3306 27017 6379 9200 5601; do
    if lsof -Pi :$port -sTCP:LISTEN -t >/dev/null 2>&1; then
        print_warning "端口 $port 已被占用"
    fi
done

# 启动服务
print_info "正在启动数据库服务..."
if ! $DOCKER_COMPOSE_CMD up -d; then
    print_error "服务启动失败"
    print_info "查看详细日志："
    $DOCKER_COMPOSE_CMD logs --tail=50
    exit 1
fi

# 等待服务启动并检查健康状态
print_info "等待服务启动..."
max_attempts=30
attempt=0

services=$($DOCKER_COMPOSE_CMD ps --services --filter "status=running")

while [[ $attempt -lt $max_attempts ]]; do
    services=$($DOCKER_COMPOSE_CMD ps --services --filter "status=running")
    if [[ -n "$services" ]]; then
        # 检查关键服务是否健康
        healthy_services=0
        total_services=$($DOCKER_COMPOSE_CMD ps -q | wc -l)

        for service in mysql mongodb redis elasticsearch; do
            if $DOCKER_COMPOSE_CMD ps $service | grep -q "Up"; then
                ((healthy_services++))
            fi
        done

        if [[ $healthy_services -ge 3 ]]; then
            print_success "核心服务已正常启动"
            break
        fi
    fi

    ((attempt++))
    if [[ $attempt -lt $max_attempts ]]; then
        echo -n "."
        sleep 2
    fi
done

if [[ $attempt -eq $max_attempts ]]; then
    print_error "服务启动超时"
    print_info "服务状态："
    $DOCKER_COMPOSE_CMD ps
    print_info "查看日志："
    $DOCKER_COMPOSE_CMD logs --tail=30
    exit 1
fi

# 显示服务状态
echo ""
echo -e "${GREEN}==================================${NC}"
echo -e "${GREEN}服务状态：${NC}"
echo -e "${GREEN}==================================${NC}"
$DOCKER_COMPOSE_CMD ps

# 获取服务信息
echo ""
echo -e "${BLUE}==================================${NC}"
echo -e "${BLUE}服务访问信息：${NC}"
echo -e "${BLUE}==================================${NC}"

# 从.env文件读取配置
if [[ -f ".env" ]]; then
    source .env
    echo -e "• ${GREEN}MySQL${NC}: ${YELLOW}localhost:${MYSQL_PORT}${NC} (user: ${YELLOW}root${NC}, password: ${YELLOW}${MYSQL_ROOT_PASSWORD}${NC}, database: ${YELLOW}${MYSQL_DATABASE}${NC})"
    echo -e "• ${GREEN}MongoDB${NC}: ${YELLOW}localhost:${MONGODB_PORT}${NC} (user: ${YELLOW}${MONGODB_ROOT_USERNAME}${NC}, password: ${YELLOW}${MONGODB_ROOT_PASSWORD}${NC})"
    echo -e "• ${GREEN}Redis${NC}: ${YELLOW}localhost:${REDIS_PORT}${NC} (password: ${YELLOW}${REDIS_PASSWORD}${NC})"
    echo -e "• ${GREEN}Elasticsearch${NC}: ${YELLOW}http://localhost:${ELASTICSEARCH_PORT}${NC}"
    echo -e "• ${GREEN}Kibana${NC}: ${YELLOW}http://localhost:${KIBANA_PORT}${NC}"
else
    echo -e "• ${GREEN}MySQL${NC}: ${YELLOW}localhost:3306${NC}"
    echo -e "• ${GREEN}MongoDB${NC}: ${YELLOW}localhost:27017${NC}"
    echo -e "• ${GREEN}Redis${NC}: ${YELLOW}localhost:6379${NC}"
    echo -e "• ${GREEN}Elasticsearch${NC}: ${YELLOW}http://localhost:9200${NC}"
    echo -e "• ${GREEN}Kibana${NC}: ${YELLOW}http://localhost:5601${NC}"
fi

echo ""
echo -e "${BLUE}==================================${NC}"
echo -e "${BLUE}管理命令：${NC}"
echo -e "${BLUE}==================================${NC}"
echo -e "• 查看服务状态: ${YELLOW}docker compose ps${NC}"
echo -e "• 查看服务日志: ${YELLOW}docker compose logs -f [service_name]${NC}"
echo -e "• 停止服务: ${YELLOW}./scripts/stop.sh${NC}"
echo -e "• 重启服务: ${YELLOW}docker compose restart [service_name]${NC}"

print_success "数据库环境启动完成！"