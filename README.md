# 🗄️ 本地数据库环境

一个使用 Docker Compose 构建的本地多数据库环境，包含 MySQL、MongoDB、Redis、Elasticsearch 和 Kibana。所有配置通过 `.env` 文件统一管理。

## ✨ 特性

- 🚀 **一键部署**: 使用 Docker Compose 快速启动多个数据库服务
- 🔧 **配置灵活**: 通过 `.env` 文件统一管理所有配置
- 📁 **数据持久化**: 所有数据库数据保存在本地，容器重启不丢失
- 📝 **日志管理**: 独立的日志目录，便于故障排查
- 🎯 **健康检查**: 内置健康检查机制，确保服务稳定运行
- 🔍 **监控友好**: 集成 Kibana 用于 Elasticsearch 数据可视化
- 🛠️ **开发优化**: 针对开发环境进行性能和安全优化

## 📋 前置要求

- Docker Engine 20.10+
- Docker Compose 2.0+
- 至少 8GB 可用内存
- 至少 10GB 磁盘空间

## 🚀 快速开始

### 1. 克隆项目

```bash
git clone git@github.com:liuxpng/local-database-environment.git
cd local-database-environment
```

### 2. 配置文件

```bash
# 复制示例配置文件（可选）
cp .env.example .env

# 编辑配置文件（根据需要修改）
nano .env
```

### 3. 启动服务

```bash
# 使用优化版启动脚本
./scripts/start.sh
```

### 4. 验证服务

```bash
# 查看服务状态
docker compose ps

# 查看服务日志
docker compose logs
```

## 📊 服务访问信息

| 服务 | 地址 | 端口 | 默认凭据 | 认证状态 | 说明 |
|------|------|------|----------|----------|------|
| MySQL | localhost | 3306 | root/admin123 | ✅ 需要认证 | 关系型数据库 |
| MongoDB | localhost | 27017 | root/mongodb123 | ✅ 需要认证 | 文档型数据库 |
| Redis | localhost | 6379 | redis123 | ✅ 需要认证 | 内存数据库 |
| Elasticsearch | localhost | 9200 | 无认证 | ❌ 无需认证 | 搜索引擎 |
| Kibana | localhost | 5601 | 通过Web界面登录 | ❌ 无需认证 | 数据可视化 |

### 🔐 认证配置说明

#### Elasticsearch & Kibana 认证配置
- **Elasticsearch**: 禁用认证 (`xpack.security.enabled=false`)，允许开放访问
- **Kibana**: 开放访问，无需密码

#### 访问方式
```bash
# Elasticsearch - 无需认证
curl http://localhost:9200/_cluster/health

# Kibana - 通过Web界面登录
# 访问 http://localhost:5601 无需登录，自动进入Kibana页面
```

## 🔧 管理脚本

### 服务管理（优化版）
```bash
# 启动服务 - 包含端口检查、健康验证、智能等待
./scripts/start.sh

# 停止服务 - 优雅停止、超时处理、使用统计
./scripts/stop.sh
```

### 手动 Docker 命令
```bash
# 查看服务状态
docker compose ps

# 查看日志
docker compose logs -f [service-name]

# 重启单个服务
docker compose restart [service-name]

# 进入容器
docker compose exec [service-name] bash

# 查看资源使用
docker stats
```


## 📁 项目结构

```
local-database-environment/
├── .env.example                  # 主配置文件(示例文件)
├── docker-compose.yml            # Docker Compose 编排文件
├── data/                         # 数据持久化目录
│   ├── mysql/
│   ├── mongodb/
│   ├── redis/
│   └── elasticsearch/
├── logs/                         # 日志目录
│   ├── mysql/
│   ├── mongodb/
│   ├── redis/
│   ├── elasticsearch/
│   └── kibana/
├── scripts/                      # 管理脚本（优化版）
│   ├── start.sh                 # 智能启动脚本 - 端口检查、健康验证
│   ├── stop.sh                  # 优雅停止脚本 - 超时处理、使用统计
│   └── common.sh                # 公共函数库
└── README.md                    # 项目文档
```

## 🆕 脚本优化特性

### start.sh 智能启动
- ✅ **Docker 状态检查** - 启动前验证 Docker 是否运行
- ✅ **配置文件验证** - 检查 `.env` 文件完整性
- ✅ **端口占用检测** - 自动检测关键端口是否被占用
- ✅ **智能等待机制** - 循环检查服务健康状况，最长等待60秒
- ✅ **彩色输出** - 清晰的颜色区分信息类型
- ✅ **详细服务信息** - 从 `.env` 读取配置显示连接信息
- ✅ **健康状态检查** - 验证核心服务是否正常启动
- ✅ **错误处理和恢复** - 完善的错误检测和日志查看

### stop.sh 优雅停止
- ✅ **依赖顺序停止** - 按 Kibana→Elasticsearch→Redis→MongoDB→MySQL 顺序
- ✅ **超时处理** - 60秒超时时间，超时则强制停止
- ✅ **服务状态验证** - 停止前显示当前运行的服务
- ✅ **磁盘使用统计** - 显示数据和日志目录大小
- ✅ **用户确认机制** - 执行前需要用户确认
- ✅ **错误恢复** - 优雅停止失败时尝试强制停止
- ✅ **后续操作建议** - 提供清理、备份等操作提示

## 💾 数据备份与恢复

### 备份数据
```bash
# 备份数据目录
tar -czf backup-$(date +%Y%m%d-%H%M%S).tar.gz data/

# 备份日志目录
tar -czf logs-backup-$(date +%Y%m%d-%H%M%S).tar.gz logs/

# 备份配置文件
tar -czf config-backup-$(date +%Y%m%d-%H%M%S).tar.gz .env docker-compose.yml
```

### 恢复数据
```bash
# 恢复数据（确保服务已停止）
./scripts/stop.sh
tar -xzf backup-20231101-120000.tar.gz

# 重新启动服务
./scripts/start.sh
```

### 清理环境
```bash
# 停止服务
./scripts/stop.sh

# 清理数据和日志（谨慎操作）
rm -rf data/ logs/

# 重启服务将重新创建目录
./scripts/start.sh
```

## ⚙️ 配置说明

### 基础配置
```bash
# 项目名称
COMPOSE_PROJECT_NAME=local-db-env
NETWORK_NAME=db-network

# 时区
TZ=Asia/Shanghai
```

### MySQL 配置
```bash
MYSQL_VERSION=8.0
MYSQL_ROOT_PASSWORD=admin123
MYSQL_DATABASE=testdb
MYSQL_PORT=3306
```

### MongoDB 配置
```bash
MONGODB_VERSION=6.0
MONGODB_PORT=27017
MONGODB_DATABASE=testdb
# MongoDB认证
MONGODB_ROOT_USERNAME=root
MONGODB_ROOT_PASSWORD=mongodb123
```

### Redis 配置
```bash
REDIS_VERSION=7.0
REDIS_PORT=6379
REDIS_MAXMEMORY=512mb
REDIS_MAXMEMORY_POLICY=allkeys-lru
# Redis认证
REDIS_PASSWORD=redis123
```

### Elasticsearch 配置
```bash
ELASTICSEARCH_VERSION=9.1.4
ELASTICSEARCH_PORT=9200
ELASTICSEARCH_CLUSTER_NAME=local-cluster
ELASTICSEARCH_NODE_NAME=local-node
ELASTICSEARCH_HEAP_SIZE=1g
```

### Kibana 配置
```bash
KIBANA_VERSION=9.1.4
KIBANA_PORT=5601
KIBANA_ELASTICSEARCH_HOST=elasticsearch:9200
```

## 🔐 安全说明

⚠️ **开发环境警告**:
- 本配置为开发环境，部分服务未启用安全认证
- 请勿在生产环境中直接使用
- 建议添加防火墙规则和访问控制

### 当前认证配置
- **MySQL**: ✅ 启用认证 (root/admin123)
- **MongoDB**: ✅ 启用认证 (root/mongodb123)
- **Redis**: ✅ 启用认证 (redis123)
- **Elasticsearch**: ❌ 禁用认证 (开放访问)
- **Kibana**: ❌ 禁用认证 (开放访问)

### 生产环境安全建议
```bash
# 启用身份验证
# MySQL: 设置复杂密码，限制远程访问
# MongoDB: 启用SCRAM认证
# Redis: 设置requirepass
# Elasticsearch: 启用X-Pack安全功能
# Kibana: 配置SSL/TLS加密
```

## 🛡️ 备份与恢复

### 数据备份
```bash
# MySQL备份
docker-compose exec mysqldump -u root -p${MYSQL_ROOT_PASSWORD} database_name > backup.sql

# MongoDB备份
docker-compose exec mongodump --out /backup

# Redis备份
cp data/redis/dump.rdb backup/redis-dump.rdb

# Elasticsearch备份
# 使用快照功能或 elasticdump
```

### 数据恢复
```bash
# MySQL恢复
docker-compose exec mysql mysql -u root -p${MYSQL_ROOT_PASSWORD} database_name < backup.sql

# MongoDB恢复
docker-compose exec mongorestore /backup

# Redis恢复
cp backup/redis-dump.rdb data/redis/dump.rdb
```

## 🔄 版本升级

1. 备份当前数据和配置
2. 修改 `.env` 文件中的版本号
3. 重新构建镜像：`docker-compose build --no-cache`
4. 重新启动服务：`docker-compose up -d`

## 🤝 贡献

欢迎提交 Issue 和 Pull Request 来帮助改进项目。

## 📄 许可证

MIT License

## 🆘 支持

如遇到问题，请：
1. 检查日志文件
2. 确认端口未被占用
3. 验证配置文件的语法
4. 提交 Issue 寻求帮助

---

**注意**: 本项目仅供学习和开发使用，不建议在生产环境中直接使用。在生产环境部署前，请确保实施适当的安全措施和性能调优。