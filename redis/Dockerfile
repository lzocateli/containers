ARG VALKEY_BASE_IMAGE=docker.io/valkey/valkey@sha256:9ab374a75bc29ec827307db7fb922365ce1e0af211366a886cbf4cc1aa74d93b
FROM ${VALKEY_BASE_IMAGE}

LABEL org.opencontainers.image.title="Valkey 9.1.5" \
	org.opencontainers.image.description="Servidor Valkey compatível com o protocolo Redis e persistência AOF" \
	org.opencontainers.image.source="https://github.com/lzocateli/containers/tree/main/redis" \
	org.opencontainers.image.documentation="https://github.com/lzocateli/containers/tree/main/redis" \
	org.opencontainers.image.url="https://hub.docker.com/r/lzocateli/redis" \
	org.opencontainers.image.version="9.1.5-v1" \
	org.opencontainers.image.licenses="BSD-3-Clause"

COPY --chown=0:0 --chmod=0444 valkey.conf /usr/local/etc/valkey/valkey.conf
COPY --chown=0:0 --chmod=0444 users.acl /usr/local/etc/valkey/users.acl
RUN chmod 0555 /usr/local/etc/valkey

EXPOSE 6379

HEALTHCHECK --start-period=10s --interval=30s --timeout=5s --retries=3 \
	CMD ["valkey-cli", "--no-auth-warning", "--user", "healthcheck", "--pass", "healthcheck", "ping"]

USER 999:999

CMD ["valkey-server", "/usr/local/etc/valkey/valkey.conf"]
