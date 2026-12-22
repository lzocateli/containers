FROM docker.io/gitea/gitea:28.5.0-rootless@sha256:90653821ae0010ec43d8cc186521dc4a967f24c48b28cece3200468e5409da06

LABEL org.opencontainers.image.title="Gitea rootless para o homelab" \
      org.opencontainers.image.description="Gitea 28.5.0 rootless com pacotes Alpine atualizados" \
      org.opencontainers.image.source="https://github.com/lzocateli/containers" \
      org.opencontainers.image.documentation="https://github.com/lzocateli/containers/tree/main/gitea" \
      org.opencontainers.image.url="https://about.gitea.com/" \
      org.opencontainers.image.version="28.5.0-rootless-v1"

USER root
RUN apk upgrade --no-cache
USER 1000:1000
