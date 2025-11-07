ARG MYSQL_VERSION
FROM mysql:${MYSQL_VERSION}

# 设置环境变量
ENV MYSQL_ROOT_PASSWORD=${MYSQL_ROOT_PASSWORD} \
    MYSQL_DATABASE=${MYSQL_DATABASE} \
    MYSQL_USER=${MYSQL_USER} \
    MYSQL_PASSWORD=${MYSQL_PASSWORD}

# 拷贝配置文件
COPY my.cnf /etc/mysql/conf.d/my.cnf

# 设置权限
RUN chmod 644 /etc/mysql/conf.d/my.cnf

# 暴露端口
EXPOSE 3306

# 健康检查
HEALTHCHECK --interval=30s --timeout=10s --retries=3 \
  CMD mysqladmin ping -h localhost -u root -p${MYSQL_ROOT_PASSWORD}