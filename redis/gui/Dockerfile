ARG REDIS_GUI_BASE_IMAGE=docker.io/patrikx3/p3x-redis-ui@sha256:f19eb45b06944ab2ef15b3f3060d9d4249935e38a244797f91f3ae714c3cfbfa
FROM ${REDIS_GUI_BASE_IMAGE}

LABEL org.opencontainers.image.title="P3X Redis UI 2026.10.100-v1" \
	org.opencontainers.image.description="Interface web para administrar servidores compatíveis com o protocolo Redis" \
	org.opencontainers.image.source="https://github.com/lzocateli/containers/tree/main/redis/gui" \
	org.opencontainers.image.documentation="https://github.com/lzocateli/containers/tree/main/redis/gui" \
	org.opencontainers.image.url="https://hub.docker.com/r/lzocateli/redis-gui" \
	org.opencontainers.image.version="2026.10.100-v1" \
	org.opencontainers.image.licenses="MIT"

# Pacotes do sistema com correcoes de seguranca publicadas depois da base fixada.
RUN apt-get update \
	&& DEBIAN_FRONTEND=noninteractive apt-get upgrade --yes --no-install-recommends \
	&& rm -rf /var/lib/apt/lists/*

# proxy-addr 2.0.8 corrige CVE-2026-90711; o P3X 2026.10.100 ainda empacota a 2.0.7.
# As dependencias (forwarded 0.2.0, ipaddr.js 1.9.1) sao as mesmas, entao so o pacote muda.
ARG PROXY_ADDR_VERSION=2.0.8
RUN cd /tmp \
	&& npm pack "proxy-addr@${PROXY_ADDR_VERSION}" --silent \
	&& dir=/usr/local/lib/node_modules/p3x-redis-ui/node_modules/proxy-addr \
	&& test -f "$dir/package.json" \
	&& rm -rf "$dir" \
	&& mkdir -p "$dir" \
	&& tar -xzf "proxy-addr-${PROXY_ADDR_VERSION}.tgz" -C "$dir" --strip-components=1 \
	&& rm -f "proxy-addr-${PROXY_ADDR_VERSION}.tgz" \
	&& npm cache clean --force

# vite e ferramenta de build do frontend (a interface ja vem compilada em dist/) e o
# servidor nao o importa; a 8.2.2 empacotada tem CVE-2026-140097 e a correcao exige
# outra versao do rolldown. Removido do runtime.
RUN rm -rf /usr/local/lib/node_modules/p3x-redis-ui/node_modules/vite

RUN mkdir -p /settings \
	&& chown 10001:0 /settings \
	&& chmod 0770 /settings

EXPOSE 7843

USER 10001:0
