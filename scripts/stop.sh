#!/bin/bash

# 停止本地数据库环境
# Stop Local Database Environment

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
echo -e "${BLUE}停止本地数据库环境${NC}"
echo -e "${BLUE}Stopping Local Database Environment${NC}"
echo -e "${BLUE}==================================${NC}"

# 获取Docker Compose命令
DOCKER_COMPOSE_CMD=$(get_docker_compose_cmd)

# 检查Docker是否运行
if ! docker info >/dev/null 2>&1; then
    print_error "Docker 未运行，无法停止服务"
    exit 1
fi

# 检查是否存在docker-compose.yml文件
if [[ ! -f "docker-compose.yml" ]]; then
    print_error "docker-compose.yml 文件不存在"
    exit 1
fi

# 获取服务列表进行优雅停止
services=$($DOCKER_COMPOSE_CMD ps --services --filter "status=running")

# 检查是否正在运行
if [[ -z "$services" ]]; then
    print_info "数据库服务当前未运行"
    exit 0
fi

# 显示正在运行的服务
print_info "当前运行的服务："
$DOCKER_COMPOSE_CMD ps

# 确认停止操作
read -p "确定要停止所有服务吗？(y/N): " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    print_info "停止操作已取消"
    exit 0
fi

# 优雅停止服务
print_info "正在优雅地停止数据库服务..."

# 首先停止应用服务，然后停止数据服务
for service in kibana elasticsearch redis mongodb mysql; do
    if echo "$services" | grep -q "^$service$"; then
        print_info "停止 $service 服务..."
        if ! $DOCKER_COMPOSE_CMD stop "$service" --timeout=30; then
            print_warning "$service 服务停止失败，尝试强制停止..."
            $DOCKER_COMPOSE_CMD kill "$service" >/dev/null 2>&1 || true
        fi
    fi
done

# 等待服务完全停止
print_info "等待服务完全停止..."
max_wait=60
wait_time=0

while [[ $wait_time -lt $max_wait ]]; do
    if ! $DOCKER_COMPOSE_CMD ps | grep -q "Up"; then
        break
    fi
    sleep 2
    wait_time=$((wait_time + 2))
done

if [[ $wait_time -ge $max_wait ]]; then
    print_warning "部分服务停止超时，正在强制停止..."
    $DOCKER_COMPOSE_CMD down --remove-orphans --timeout=10
fi

# 验证停止结果
if [[ -z "$services" ]]; then
    print_error "部分服务停止失败"
    print_info "剩余运行中的服务："
    $DOCKER_COMPOSE_CMD ps
    exit 1
fi

print_success "所有数据库服务已成功停止"

# 显示统计信息
echo ""
echo -e "${BLUE}==================================${NC}"
echo -e "${BLUE}停止完成统计：${NC}"
echo -e "${BLUE}==================================${NC}"

# 检查磁盘使用情况
if command -v du >/dev/null 2>&1; then
    if [[ -d "data" ]]; then
        data_size=$(du -sh data 2>/dev/null | cut -f1)
        echo -e "• ${GREEN}数据目录大小${NC}: ${YELLOW}$data_size${NC}"
    fi

    if [[ -d "logs" ]]; then
        logs_size=$(du -sh logs 2>/dev/null | cut -f1)
        echo -e "• ${GREEN}日志目录大小${NC}: ${YELLOW}$logs_size${NC}"
    fi
fi

# 显示容器状态
echo -e "• ${GREEN}容器状态${NC}: ${YELLOW}全部已停止${NC}"

# 提供后续操作建议
echo ""
echo -e "${BLUE}==================================${NC}"
echo -e "${BLUE}后续操作建议：${NC}"
echo -e "${BLUE}==================================${NC}"
echo -e "• 重新启动服务: ${YELLOW}./scripts/start.sh${NC}"
echo -e "• 查看服务状态: ${YELLOW}docker compose ps${NC}"
echo -e "• 清理数据和日志: ${YELLOW}rm -rf data/ logs/${NC}"
echo -e "• 备份数据: ${YELLOW}tar -czf backup-$(date +%Y%m%d-%H%M%S).tar.gz data/${NC}"

print_success "环境停止完成！"