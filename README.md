# 🗄️ 本地数据库环境

一个使用 Docker Compose 构建的本地多数据库环境，包含 MySQL、MongoDB、Redis、Elasticsearch 和 Kibana。所有配置通过 `.env` 文件统一管理。

[English Version](#english-version)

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
git clone <your-repo-url>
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
# 使用安装脚本（推荐）
./scripts/install.sh

# 或者直接启动
./scripts/start.sh
```

### 4. 验证服务

```bash
./scripts/status.sh
```

## 📊 服务访问信息

| 服务 | 地址 | 端口 | 默认凭据 | 说明 |
|------|------|------|----------|------|
| MySQL | localhost | 3306 | root/admin123 | 关系型数据库 |
| MongoDB | localhost | 27017 | 无认证 | 文档型数据库 |
| Redis | localhost | 6379 | 无认证 | 内存数据库 |
| Elasticsearch | localhost | 9200 | 无认证 | 搜索引擎 |
| Kibana | localhost | 5601 | 无认证 | 数据可视化 |

## 🔧 管理脚本

### 服务管理
```bash
# 启动服务
./scripts/start.sh

# 停止服务
./scripts/stop.sh

# 检查状态
./scripts/status.sh

# 重置数据（会删除所有数据）
./scripts/reset.sh
```

### Docker 命令
```bash
# 查看日志
docker-compose logs -f [service-name]

# 重启单个服务
docker-compose restart [service-name]

# 进入容器
docker-compose exec [service-name] bash

# 查看资源使用
docker stats
```

## 📁 项目结构

```
local-database-environment/
├── .env                          # 主配置文件
├── docker-compose.yml            # Docker Compose 编排文件
├── mysql/                        # MySQL配置
│   ├── Dockerfile
│   ├── my.cnf                    # MySQL配置
│   └── init/
│       └── init.sql              # 初始化脚本
├── mongodb/                      # MongoDB配置
│   ├── Dockerfile
│   └── mongod.conf              # MongoDB配置
├── redis/                        # Redis配置
│   ├── Dockerfile
│   └── redis.conf               # Redis配置
├── elasticsearch/                # Elasticsearch配置
│   ├── Dockerfile
│   └── elasticsearch.yml        # ES配置
├── kibana/                       # Kibana配置
│   ├── Dockerfile
│   └── kibana.yml               # Kibana配置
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
├── scripts/                      # 管理脚本
│   ├── install.sh               # 安装脚本
│   ├── start.sh                 # 启动脚本
│   ├── stop.sh                  # 停止脚本
│   ├── status.sh                # 状态检查
│   └── reset.sh                 # 重置脚本
└── README.md                    # 项目文档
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
MYSQL_USER=testuser
MYSQL_PASSWORD=testpass
MYSQL_PORT=3306
```

### MongoDB 配置
```bash
MONGODB_VERSION=6.0
MONGODB_PORT=27017
MONGODB_DATABASE=testdb
```

### Redis 配置
```bash
REDIS_VERSION=7.0
REDIS_PORT=6379
REDIS_MAXMEMORY=512mb
REDIS_MAXMEMORY_POLICY=allkeys-lru
```

### Elasticsearch 配置
```bash
ELASTICSEARCH_VERSION=8.8.0
ELASTICSEARCH_PORT=9200
ELASTICSEARCH_CLUSTER_NAME=local-cluster
ELASTICSEARCH_HEAP_SIZE=1g
```

### Kibana 配置
```bash
KIBANA_VERSION=8.8.0
KIBANA_PORT=5601
```

## 📈 性能优化

### MySQL 优化
- 合理配置 `innodb_buffer_pool_size`
- 启用查询缓存
- 配置适当的字符集

### MongoDB 优化
- 使用 WiredTiger 存储引擎
- 启用压缩功能

### Redis 优化
- 合理设置最大内存限制
- 选择合适的淘汰策略
- 配置持久化策略

### Elasticsearch 优化
- 调整 JVM 堆内存大小
- 配置合适的分片数量
- 启用缓存机制

## 🔐 安全说明

⚠️ **开发环境警告**:
- 本配置为开发环境，未启用安全认证
- 请勿在生产环境中直接使用
- 建议添加防火墙规则和访问控制

### 生产环境安全建议
```bash
# 启用身份验证
# MySQL: 设置复杂密码，限制远程访问
# MongoDB: 启用SCRAM认证
# Redis: 设置requirepass
# Elasticsearch: 启用X-Pack安全功能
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