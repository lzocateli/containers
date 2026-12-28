# syntax=docker/dockerfile:1

# docker.io/library/alpine:3.25.1 (base oficial) + unbound do repositório main do Alpine.
FROM docker.io/library/alpine@sha256:deacde40308b959536d03736c06b3d40e090189155a25fe244ec5c606cf9dc2e

ARG UNBOUND_VERSION=1.26.3-r0

# drill (ldns-tools) só para o teste de saúde, que pergunta "localhost" (zona local do unbound):
# prova que o processo responde sem depender da internet.
RUN apk upgrade --no-cache \
  && apk add --no-cache dnssec-root drill "unbound=${UNBOUND_VERSION}" \
  && addgroup -S -g 10053 resolver \
  && adduser -S -D -H -u 10053 -G resolver -s /sbin/nologin resolver \
  && install -d -o 10053 -g 10053 -m 0750 /var/lib/unbound

COPY --chown=root:root --chmod=0644 unbound.conf /etc/unbound/unbound.conf
COPY --chown=root:root --chmod=0755 entrypoint.sh /usr/local/bin/entrypoint.sh

USER 10053:10053

EXPOSE 5353/udp 5353/tcp

HEALTHCHECK --interval=30s --timeout=5s --start-period=20s --retries=3 \
  CMD ["drill", "-Q", "-p", "5353", "@127.0.0.1", "localhost", "A"]

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]

LABEL org.opencontainers.image.title="lzocateli/unbound" \
  org.opencontainers.image.description="Unbound 1.26.3 (Alpine 3.25) recursivo com DNSSEC, sem root, na porta 5353, para o MTA consultar DNSBL." \
  org.opencontainers.image.source="https://github.com/lzocateli/containers" \
  org.opencontainers.image.documentation="https://github.com/lzocateli/containers/tree/main/unbound" \
  org.opencontainers.image.url="https://nlnetlabs.nl/projects/unbound/" \
  org.opencontainers.image.licenses="BSD-3-Clause" \
  org.opencontainers.image.version="1.26.3-v2"
