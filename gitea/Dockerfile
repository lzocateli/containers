FROM docker.io/gitea/gitea:1.27.3-rootless@sha256:1c17ecaead42eb3b5391553d8708103a4beb0e86edf5b9ebc1eb269c318845f2

LABEL org.opencontainers.image.title="Gitea rootless para o homelab" \
      org.opencontainers.image.description="Gitea 1.27.3 rootless com pacotes Alpine atualizados" \
      org.opencontainers.image.source="https://github.com/lzocateli/containers" \
      org.opencontainers.image.documentation="https://github.com/lzocateli/containers/tree/main/gitea" \
      org.opencontainers.image.url="https://about.gitea.com/" \
      org.opencontainers.image.version="1.27.3-rootless-v1"

USER root
RUN apk upgrade --no-cache
USER 1000:1000
