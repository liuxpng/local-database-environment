ARG ELASTICSEARCH_VERSION
FROM docker.elastic.co/elasticsearch/elasticsearch:${ELASTICSEARCH_VERSION}

# 设置为开发模式（单节点）
ENV discovery.type=single-node

# 创建自定义插件目录
RUN mkdir -p /usr/share/elasticsearch/plugins/custom

# 拷贝配置文件
COPY elasticsearch.yml /usr/share/elasticsearch/config/elasticsearch.yml

# 设置权限
RUN chown elasticsearch:elasticsearch /usr/share/elasticsearch/config/elasticsearch.yml

# 暴露端口
EXPOSE 9200 9300

# 健康检查
HEALTHCHECK --interval=30s --timeout=10s --retries=3 \
  CMD curl -f http://localhost:9200/_cluster/health || exit 1