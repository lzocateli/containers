# syntax=docker/dockerfile:1
ARG NEXTCLOUD_VERSION=35.0.1
ARG NEXTCLOUD_BASE=docker.io/library/nextcloud:${NEXTCLOUD_VERSION}-apache@sha256:8f2f0e93aca5e9457019933936dea1f313052e72c696b4aecb31580a208b859f

FROM ${NEXTCLOUD_BASE}

ARG NEXTCLOUD_VERSION

LABEL org.opencontainers.image.title="lzocateli/nextcloud" \
  org.opencontainers.image.description="Nextcloud Community Apache com a imagem upstream fixada por versao e digest." \
  org.opencontainers.image.source="https://github.com/lzocateli/containers" \
  org.opencontainers.image.documentation="https://github.com/lzocateli/containers/tree/main/nextcloud" \
  org.opencontainers.image.url="https://github.com/lzocateli/containers/tree/main/nextcloud" \
  org.opencontainers.image.version="${NEXTCLOUD_VERSION}-r2"

# Pacotes do sistema com correcoes de seguranca publicadas depois da base fixada.
RUN apt-get update \
  && DEBIAN_FRONTEND=noninteractive apt-get upgrade --yes --no-install-recommends \
  && rm -rf /var/lib/apt/lists/*

HEALTHCHECK --interval=30s --timeout=5s --start-period=10m --retries=3 \
  CMD ["php", "-r", "$headers = @get_headers('http://127.0.0.1/status.php'); exit(($headers && str_contains($headers[0], '200')) ? 0 : 1);"]