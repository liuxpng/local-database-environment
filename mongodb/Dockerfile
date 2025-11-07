ARG MONGODB_VERSION
FROM mongo:${MONGODB_VERSION}

# 设置环境变量
ENV MONGO_INITDB_DATABASE=${MONGODB_DATABASE}

# 拷贝配置文件
COPY mongod.conf /etc/mongod.conf

# 创建日志目录
RUN mkdir -p /var/log/mongodb && \
    chmod 777 /var/log/mongodb

# 暴露端口
EXPOSE 27017

# 健康检查
HEALTHCHECK --interval=30s --timeout=10s --retries=3 \
  CMD mongosh --eval "db.adminCommand('ping')" || exit 1