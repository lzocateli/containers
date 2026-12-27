# syntax=docker/dockerfile:1

# ghcr.io/bulwarkmail/webmail:1.26.1 (edição completa, Node.js), imagem oficial que já roda como
# nextjs (1001). Webmail JMAP para o Stalwart: e-mail, calendário, contatos e arquivos.
FROM ghcr.io/bulwarkmail/webmail@sha256:67c73c1c5b876cc5020fddf79fd6ac879dd1780cb0fb231caba38c0ab49610fd

USER root
# Pacotes do Alpine atualizados no build (correções de segurança publicadas depois da base).
RUN apk upgrade --no-cache

# Sem root. Todo o estado fica em /app/data (bind mount gravável pelo UID 1001); não há banco.
USER 1001:65533

# Telemetria desligada por padrão (heartbeat para o projeto).
ENV BULWARK_TELEMETRY=off

HEALTHCHECK --interval=30s --timeout=5s --start-period=30s --retries=3 \
  CMD ["node", "/app/healthcheck.mjs"]

LABEL org.opencontainers.image.title="lzocateli/bulwark" \
  org.opencontainers.image.description="Bulwark Webmail 1.26.1 (JMAP: e-mail, calendário, contatos e arquivos) para o Stalwart, sem root." \
  org.opencontainers.image.source="https://github.com/lzocateli/containers" \
  org.opencontainers.image.documentation="https://github.com/lzocateli/containers/tree/main/bulwark" \
  org.opencontainers.image.url="https://bulwarkmail.org" \
  org.opencontainers.image.licenses="AGPL-3.0-only" \
  org.opencontainers.image.version="1.26.1-v1"
