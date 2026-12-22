# syntax=docker/dockerfile:1

# prompve/prometheus-pve-exporter:3.12.0 (Alpine)
FROM docker.io/prompve/prometheus-pve-exporter@sha256:e49466559449074596e762dd09c9a76c9be9b6a1ffacf7bc8ceb827169cb180e
LABEL org.opencontainers.image.title="lzocateli/pve-exporter" \
      org.opencontainers.image.description="Prometheus PVE exporter 3.12.0 oficial com pacotes Alpine e Python atualizados no build" \
      org.opencontainers.image.source="https://github.com/lzocateli/containers" \
      org.opencontainers.image.documentation="https://github.com/lzocateli/containers/tree/main/pve-exporter" \
      org.opencontainers.image.url="https://github.com/prometheus-pve/prometheus-pve-exporter" \
      org.opencontainers.image.version="3.12.0-v1"

USER root
# O pip (sistema e venv) não é usado em execução e traz dependências vendorizadas vulneráveis.
RUN apk upgrade --no-cache \
    && apk del --no-cache py3-pip \
    && /opt/prometheus-pve-exporter/bin/python -m pip uninstall --yes --quiet pip
USER 65534:65534
