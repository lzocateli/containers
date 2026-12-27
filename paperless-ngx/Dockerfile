FROM ghcr.io/paperless-ngx/paperless-ngx:3.6.3@sha256:51992fd0d2b070a52c55b389025ee13d80991f05828f3c07b360e15d6a58b517

LABEL org.opencontainers.image.title="Paperless-ngx para o homelab" \
      org.opencontainers.image.description="Paperless-ngx 3.6.0 com pacotes Debian e Django corrigidos" \
      org.opencontainers.image.source="https://github.com/lzocateli/containers" \
      org.opencontainers.image.documentation="https://github.com/lzocateli/containers/tree/main/paperless-ngx" \
      org.opencontainers.image.url="https://docs.paperless-ngx.com/" \
      org.opencontainers.image.version="3.6.0-v1"

# A imagem upstream já roda como root (s6-overlay) e reduz privilégios via USERMAP_UID/GID.
RUN apt-get update \
    && apt-get upgrade -y --no-install-recommends \
    && rm -rf /var/lib/apt/lists/* \
    && uv pip install --system --no-cache --only-binary :all: "django==5.2.20"
