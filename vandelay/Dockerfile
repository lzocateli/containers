# syntax=docker/dockerfile:1

# Vandelay 2.0.4 (github.com/stalwartlabs/vandelay): migração para o Stalwart a partir do
# Microsoft 365 (Graph), Exchange (EWS), Google Workspace, IMAP e outros. Binário musl estático do
# release oficial, conferido por SHA-256. Uso temporário (F6 da migração do e-mail), sem portas.
# docker.io/library/alpine:3.25.1
FROM docker.io/library/alpine@sha256:deacde40308b959536d03736c06b3d40e090189155a25fe244ec5c606cf9dc2e AS download

ARG VANDELAY_VERSION=2.0.4
ARG VANDELAY_SHA256=186e9b2c991bb78d87513e5270a635ba72560c5ab238134af1427743e171c8e8

RUN apk add --no-cache curl \
  && curl -fsSL --proto "=https" --tlsv1.2 -o /tmp/vandelay.tar.gz \
    "https://github.com/stalwartlabs/vandelay/releases/download/v${VANDELAY_VERSION}/vandelay-x86_64-unknown-linux-musl.tar.gz" \
  && echo "${VANDELAY_SHA256}  /tmp/vandelay.tar.gz" | sha256sum -c - \
  && tar -xzf /tmp/vandelay.tar.gz -C /tmp \
  && install -m 0755 /tmp/vandelay-x86_64-unknown-linux-musl/vandelay /usr/local/bin/vandelay \
  && /usr/local/bin/vandelay --version

# docker.io/library/alpine:3.25.1: shell e certificados para operar o projeto (plan.toml,
# state.sqlite e arquivos por conta) num bind mount em /data.
FROM docker.io/library/alpine@sha256:deacde40308b959536d03736c06b3d40e090189155a25fe244ec5c606cf9dc2e

RUN apk upgrade --no-cache \
  && apk add --no-cache ca-certificates tzdata \
  && addgroup -S -g 10465 vandelay \
  && adduser -S -D -h /data -u 10465 -G vandelay -s /sbin/nologin vandelay \
  && install -d -o 10465 -g 10465 -m 0700 /data

COPY --from=download /usr/local/bin/vandelay /usr/local/bin/vandelay

# Sem root. No Podman rootless, o diretório do projeto montado em /data precisa pertencer a esse
# UID no namespace (podman unshare chown 10465:10465 ou a opção de volume :U), ou rode com
# --userns=keep-id --user "$(id -u):$(id -g)".
USER 10465:10465
WORKDIR /data

ENTRYPOINT ["/usr/local/bin/vandelay"]
CMD ["--help"]

LABEL org.opencontainers.image.title="lzocateli/vandelay" \
  org.opencontainers.image.description="Vandelay 2.0.4, migração para o Stalwart (Microsoft 365, Exchange, Google Workspace, IMAP), sem root." \
  org.opencontainers.image.source="https://github.com/lzocateli/containers" \
  org.opencontainers.image.documentation="https://github.com/lzocateli/containers/tree/main/vandelay" \
  org.opencontainers.image.url="https://stalw.art/docs/migration/" \
  org.opencontainers.image.licenses="AGPL-3.0-only OR LicenseRef-SEL" \
  org.opencontainers.image.version="2.0.4-v1"
