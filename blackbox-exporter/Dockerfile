# syntax=docker/dockerfile:1

# quay.io/prometheus/blackbox-exporter:v0.30.0
FROM quay.io/prometheus/blackbox-exporter@sha256:d3ba6493692667093eba46635d7ab4ea31bc462825572990faac0bb824bdbd95
LABEL org.opencontainers.image.title="lzocateli/blackbox-exporter" \
      org.opencontainers.image.description="Blackbox exporter 0.30.0 oficial, fixado por digest" \
      org.opencontainers.image.source="https://github.com/lzocateli/containers" \
      org.opencontainers.image.documentation="https://github.com/lzocateli/containers/tree/main/blackbox-exporter" \
      org.opencontainers.image.url="https://github.com/prometheus/blackbox_exporter" \
      org.opencontainers.image.version="0.30.0-v1"

# Sondas ICMP usam socket sem privilégio; o runtime deve liberar o grupo com
# --sysctl net.ipv4.ping_group_range="65534 65534".
USER 65534:65534
