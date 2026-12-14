FROM gitea/gitea:28.4.0-rootless@sha256:15ab7fadb44981a2b781f40c712cad07066197f395100ea1c6326e14e5bb073a

LABEL org.opencontainers.image.title="Gitea rootless para o homelab" \
      org.opencontainers.image.description="Gitea 1.27.3 rootless com pacotes Alpine atualizados" \
      org.opencontainers.image.source="https://github.com/lzocateli/containers" \
      org.opencontainers.image.documentation="https://github.com/lzocateli/containers/tree/main/gitea" \
      org.opencontainers.image.url="https://about.gitea.com/" \
      org.opencontainers.image.version="1.27.3-rootless-v1"

USER root
RUN apk upgrade --no-cache
USER 1000:1000
