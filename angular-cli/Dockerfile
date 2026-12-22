# syntax=docker/dockerfile:1
ARG NODE_BASE_IMAGE=docker.io/lzocateli/node:24.22.1-bookworm-v1
ARG NODE_VERSION=24.22.1
ARG ANGULAR_CLI_VERSION=22.2.4

FROM ${NODE_BASE_IMAGE} AS runtime

ARG NODE_VERSION
ARG ANGULAR_CLI_VERSION

LABEL org.opencontainers.image.title="lzocateli/angular-cli" \
  org.opencontainers.image.description="Angular CLI 22 sobre Node.js 24 LTS para scaffolding, build e desenvolvimento de projetos Angular." \
  org.opencontainers.image.source="https://github.com/lzocateli/containers" \
  org.opencontainers.image.documentation="https://github.com/lzocateli/containers/tree/main/angular-cli" \
  org.opencontainers.image.url="https://github.com/lzocateli/containers/tree/main/angular-cli" \
  org.opencontainers.image.version="${ANGULAR_CLI_VERSION}-node${NODE_VERSION}-bookworm-v1"

ENV NG_CLI_ANALYTICS=false \
  NPM_CONFIG_UPDATE_NOTIFIER=false

USER root

RUN npm install --global "@angular/cli@${ANGULAR_CLI_VERSION}" \
  && npm cache clean --force

COPY docker-entrypoint.sh /usr/local/bin/angular-entrypoint.sh
RUN sed -i 's/\r$//' /usr/local/bin/angular-entrypoint.sh \
  && chmod +x /usr/local/bin/angular-entrypoint.sh

WORKDIR /workspace
USER node

EXPOSE 4200

ENTRYPOINT ["/usr/local/bin/angular-entrypoint.sh"]
CMD ["ng", "version"]
