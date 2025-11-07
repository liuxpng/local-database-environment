#!/bin/bash

# 公共函数库 Common Functions Library
# 用于存放各脚本中重复使用的函数

# 设置颜色输出
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 打印带颜色的信息
print_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# 检查命令是否存在
check_command() {
    if ! command -v "$1" > /dev/null 2>&1; then
        print_error "未安装 $1，请先安装 $1"
        exit 1
    fi
}

# 检查Docker环境
check_docker_environment() {
    print_info "正在检查Docker环境..."
    check_command "docker"

    if command -v docker-compose > /dev/null 2>&1; then
        DOCKER_COMPOSE_CMD="docker-compose"
    elif docker compose version > /dev/null 2>&1; then
        DOCKER_COMPOSE_CMD="docker compose"
    else
        print_error "未安装Docker Compose，请先安装Docker Compose"
        exit 1
    fi

    print_success "Docker环境检查通过"
}

# 获取Docker Compose命令
get_docker_compose_cmd() {
    if command -v docker-compose > /dev/null 2>&1; then
        echo "docker-compose"
    else
        echo "docker compose"
    fi
}

# 创建必要的目录
create_directories() {
    print_info "正在创建必要的目录..."

    # 数据目录
    mkdir -p data/mysql data/mongodb data/redis data/elasticsearch

    # 日志目录
    mkdir -p logs/mysql logs/mongodb logs/redis logs/elasticsearch logs/kibana

    print_success "目录创建完成"
}

# 设置目录权限
set_directory_permissions() {
    print_info "正在设置目录权限..."

    sudo chown -R $USER:$USER data/ logs/ 2>/dev/null || true
    chmod -R 755 data/
    chmod -R 755 logs/

    print_success "权限设置完成"
}

# 检查配置文件是否存在
check_config_files() {
    print_info "正在验证配置文件..."

    if [ ! -f ".env" ]; then
        print_error "未找到.env配置文件"
        exit 1
    fi

    if [ ! -f "docker-compose.yml" ]; then
        print_error "未找到docker-compose.yml文件"
        exit 1
    fi

    print_success "配置文件验证通过"
}

# 检查端口占用情况
check_port_conflicts() {
    print_info "正在检查端口占用情况..."

    # 从.env文件加载端口配置
    if [ -f ".env" ]; then
        source .env
        ports=("${MYSQL_PORT}" "${MONGODB_PORT}" "${REDIS_PORT}" "${ELASTICSEARCH_PORT}" "${KIBANA_PORT}")
        services=("MySQL" "MongoDB" "Redis" "Elasticsearch" "Kibana")

        for i in "${!ports[@]}"; do
            port=${ports[$i]}
            service=${services[$i]}
            if lsof -i :$port > /dev/null 2>&1; then
                print_warning "端口 $port 已被占用，这可能影响 $service 服务的启动"
            fi
        done
    fi
}

# 显示服务访问信息
show_service_info() {
    echo ""
    echo "=================================="
    print_success "服务访问信息："
    echo "=================================="

    if [ -f ".env" ]; then
        source .env

        echo "MySQL:        mysql://root:${MYSQL_ROOT_PASSWORD}@localhost:${MYSQL_PORT}"
        echo "              数据库: ${MYSQL_DATABASE}"
        echo "MongoDB:      mongodb://${MONGODB_ROOT_USERNAME}:${MONGODB_ROOT_PASSWORD}@localhost:${MONGODB_PORT}"
        echo "              数据库: ${MONGODB_DATABASE}"
        echo "Redis:        redis://:${REDIS_PASSWORD}@localhost:${REDIS_PORT}"
        echo "Elasticsearch: http://${ELASTICSEARCH_USERNAME}:${ELASTICSEARCH_PASSWORD}@localhost:${ELASTICSEARCH_PORT}"
        echo "Kibana:       http://${KIBANA_USERNAME}:${KIBANA_PASSWORD}@localhost:${KIBANA_PORT}"
    fi

    echo ""
    echo "管理命令："
    echo "  查看日志： $(get_docker_compose_cmd) logs -f [service-name]"
    echo "  查看状态： ./scripts/status.sh"
    echo "  停止服务： ./scripts/stop.sh"
    echo "  重置数据： ./scripts/reset.sh"
}