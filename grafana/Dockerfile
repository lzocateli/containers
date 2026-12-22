# syntax=docker/dockerfile:1

# grafana/grafana:13.4.0 (Alpine)
FROM docker.io/grafana/grafana@sha256:0dcf4655bb133fe9f477dadc16c89b28d3da234b4598221ea693c391ac0d68b2
LABEL org.opencontainers.image.title="lzocateli/grafana" \
      org.opencontainers.image.description="Grafana 13.4.0 oficial com pacotes Alpine atualizados no build" \
      org.opencontainers.image.source="https://github.com/lzocateli/containers" \
      org.opencontainers.image.documentation="https://github.com/lzocateli/containers/tree/main/grafana" \
      org.opencontainers.image.url="https://github.com/grafana/grafana" \
      org.opencontainers.image.version="13.4.0-v1"

USER root
RUN apk upgrade --no-cache
USER 472
