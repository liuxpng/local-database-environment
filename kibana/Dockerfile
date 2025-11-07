ARG KIBANA_VERSION
FROM docker.elastic.co/kibana/kibana:${KIBANA_VERSION}

# 设置时区
USER root
RUN ln -snf /usr/share/zoneinfo/${TZ} /etc/localtime && \
    echo ${TZ} > /etc/timezone

USER kibana

# 复制配置文件
COPY kibana.yml /usr/share/kibana/config/kibana.yml

# 修改文件权限
USER root
RUN chown kibana:kibana /usr/share/kibana/config/kibana.yml && \
    chmod 644 /usr/share/kibana/config/kibana.yml

USER kibana

# 创建日志目录
RUN mkdir -p /usr/share/kibana/logs

# 健康检查
HEALTHCHECK --interval=30s --timeout=10s --retries=3 \
  CMD curl -f http://localhost:5601/api/status || exit 1

# 暴露端口
EXPOSE 5601