ARG REDIS_VERSION
FROM redis:${REDIS_VERSION}-alpine

# 安装必要的工具
RUN apk add --no-cache bash curl

# 拷贝配置文件
COPY redis.conf /usr/local/etc/redis/redis.conf

# 创建日志目录
RUN mkdir -p /var/log/redis && \
    chmod 777 /var/log/redis

# 暴露端口
EXPOSE 6379

# 健康检查
HEALTHCHECK --interval=30s --timeout=10s --retries=3 \
  CMD redis-cli ping || exit 1

# 启动命令
CMD ["redis-server", "/usr/local/etc/redis/redis.conf"]