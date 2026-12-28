# syntax=docker/dockerfile:1

# grafana/grafana:13.4.0 (Alpine)
FROM docker.io/grafana/grafana@sha256:5733544633c2af3000acf7cb689848aaa9a87f8562d15e3f27b3f0f1341263a7
LABEL org.opencontainers.image.title="lzocateli/grafana" \
      org.opencontainers.image.description="Grafana 13.4.0 oficial com pacotes Alpine atualizados no build" \
      org.opencontainers.image.source="https://github.com/lzocateli/containers" \
      org.opencontainers.image.documentation="https://github.com/lzocateli/containers/tree/main/grafana" \
      org.opencontainers.image.url="https://github.com/grafana/grafana" \
      org.opencontainers.image.version="13.4.0-v1"

USER root
RUN apk upgrade --no-cache
USER 472
