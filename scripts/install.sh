#!/bin/bash

# 本地数据库环境安装脚本
# Local Database Environment Installation Script

set -e

echo "=================================="
echo "本地数据库环境安装程序"
echo "Local Database Environment Installer"
echo "=================================="

# 检查Docker和Docker Compose
if ! command -v docker > /dev/null 2>&1; then
    echo "错误：未安装Docker，请先安装Docker"
    exit 1
fi

if ! command -v docker-compose > /dev/null 2>&1; then
    echo "错误：未安装Docker Compose，请先安装Docker Compose"
    exit 1
fi

# 显示配置信息
echo ""
echo "将要安装以下服务："
echo "1. MySQL (端口: 3306)"
echo "2. MongoDB (端口: 27017)"
echo "3. Redis (端口: 6379)"
echo "4. Elasticsearch (端口: 9200)"
echo "5. Kibana (端口: 5601)"
echo ""
read -p "是否继续安装？(y/N): " -n 1 -r
echo ""

if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "安装已取消"
    exit 0
fi

# 创建必要的目录
echo "正在创建必要的目录..."
mkdir -p data/{mysql,mongodb,redis,elasticsearch}
mkdir -p logs/{mysql,mongodb,redis,elasticsearch,kibana}

# 设置权限
echo "正在设置目录权限..."
sudo chown -R $USER:$USER data/ logs/
chmod -R 755 data/
chmod -R 755 logs/

# 验证配置文件
echo "正在验证配置文件..."
if [ ! -f ".env" ]; then
    echo "错误：未找到.env配置文件"
    exit 1
fi

if [ ! -f "docker-compose.yml" ]; then
    echo "错误：未找到docker-compose.yml文件"
    exit 1
fi

# 测试Docker Compose配置
echo "正在测试Docker Compose配置..."
docker-compose config > /dev/null

# 构建镜像
echo "正在构建镜像..."
docker-compose build --no-cache

# 显示使用说明
echo ""
echo "=================================="
echo "安装完成！"
echo "=================================="
echo ""
echo "请使用以下命令启动服务："
echo "  ./scripts/start.sh"
echo ""
echo "服务访问信息："
echo "  MySQL: mysql://localhost:3306"
echo "  MongoDB: mongodb://localhost:27017"
echo "  Redis: redis://localhost:6379"
echo "  Elasticsearch: http://localhost:9200"
echo "  Kibana: http://localhost:5601"
echo ""
echo "默认凭据："
echo "  MySQL root/密码: root/admin123"
echo ""
echo "查看状态： ./scripts/status.sh"
echo "停止服务： ./scripts/stop.sh"
echo "重置数据： ./scripts/reset.sh"