# syntax=docker/dockerfile:1

# stalwart-cli 2.0.2 (github.com/stalwartlabs/cli), binário musl estático conferido por SHA-256.
# O Ansible usa o CLI de dentro do container (podman exec) para o "apply" declarativo.
# docker.io/library/alpine:3.25.1
FROM docker.io/library/alpine@sha256:deacde40308b959536d03736c06b3d40e090189155a25fe244ec5c606cf9dc2e AS cli

ARG STALWART_CLI_VERSION=2.0.2
ARG STALWART_CLI_SHA256=71027ee7205085bb88994668fba018866de0620a4185ae758ef25ef405d694d5

RUN apk add --no-cache curl xz \
  && curl -fsSL --proto "=https" --tlsv1.2 -o /tmp/stalwart-cli.tar.xz \
    "https://github.com/stalwartlabs/cli/releases/download/v${STALWART_CLI_VERSION}/stalwart-cli-x86_64-unknown-linux-musl.tar.xz" \
  && echo "${STALWART_CLI_SHA256}  /tmp/stalwart-cli.tar.xz" | sha256sum -c - \
  && mkdir -p /tmp/cli \
  && tar -xJf /tmp/stalwart-cli.tar.xz -C /tmp/cli \
  && find /tmp/cli -type f -name stalwart-cli -exec install -m 0755 {} /usr/local/bin/stalwart-cli \; \
  && /usr/local/bin/stalwart-cli --version

# docker.io/stalwartlabs/stalwart:v1.3.2 (Debian 13), já roda como stalwart (2000:2000)
FROM docker.io/stalwartlabs/stalwart@sha256:387e8b7a1ff8b51356c67b7f9df2e4832d6f9015ed17237324a5d0207619028a

USER root
# Pacotes do Debian atualizados no build (correções de segurança publicadas depois da base).
RUN apt-get update \
  && apt-get upgrade -y --no-install-recommends \
  && rm -rf /var/lib/apt/lists/*

COPY --from=cli /usr/local/bin/stalwart-cli /usr/local/bin/stalwart-cli

# Sem root: o processo e os dados ficam com 2000:2000, o mesmo usuário da imagem oficial.
# No Podman rootless, os diretórios montados precisam pertencer a esse UID no namespace
# (podman unshare chown 2000:2000 ou a opção de volume :U).
USER 2000:2000

# Os listeners deste projeto ficam em portas altas (2525, 4650, 9930 e 8080 em HTTP interno),
# atrás do nginx. O teste de saúde usa o HTTP interno.
ENV STALWART_HEALTHCHECK_URL=http://127.0.0.1:8080/healthz/live

HEALTHCHECK --interval=30s --timeout=5s --start-period=60s --retries=5 \
  CMD ["/bin/sh", "-c", "curl -fsS -o /dev/null --max-time 4 \"$STALWART_HEALTHCHECK_URL\""]

LABEL org.opencontainers.image.title="lzocateli/stalwart" \
  org.opencontainers.image.description="Stalwart v1.3.2 (SMTP, IMAP, JMAP, CalDAV/CardDAV) com stalwart-cli 2.0.2, sem root." \
  org.opencontainers.image.source="https://github.com/lzocateli/containers" \
  org.opencontainers.image.documentation="https://github.com/lzocateli/containers/tree/main/stalwart" \
  org.opencontainers.image.url="https://stalw.art" \
  org.opencontainers.image.licenses="AGPL-3.0-only" \
  org.opencontainers.image.version="v1.3.2-v1"
