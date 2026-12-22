FROM docker.io/listmonk/listmonk:v6.2.0@sha256:f535d59e14991337a9f2d570273685378ae86b0d7698c3e00da444e3bc205286 AS upstream

FROM docker.io/library/golang:1.27.5-alpine@sha256:116c17d8c68fa18fe4d06e6701246279c4640780f2b45d91282fa33b3bc8e3b1 AS build
ENV CGO_ENABLED=0 \
    GOTOOLCHAIN=local
WORKDIR /src

ADD --checksum=sha256:52119464c87ed71a60d46f7097ddb304967d344fc1954769388a1e2d764b659b \
    https://codeload.github.com/knadh/listmonk/tar.gz/ef0a75872463f10a4848af6c547d1c057405453a /tmp/listmonk.tar.gz
RUN tar -xzf /tmp/listmonk.tar.gz --strip-components=1
COPY go.mod go.sum ./

RUN go mod download \
    && go mod verify \
    && go build -mod=readonly -trimpath \
        -ldflags="-s -w -X main.versionString=v6.2.0 -X 'main.buildString=v6.2.0 (6.2.0-v2)'" \
        -o /tmp/listmonk ./cmd \
    && go build -mod=readonly -trimpath -o /tmp/stuffbin github.com/knadh/stuffbin/stuffbin

# Preserve os assets da mesma release upstream, sem reutilizar o binário Go vulnerável.
COPY --from=upstream /listmonk/listmonk /tmp/upstream-listmonk
RUN /tmp/stuffbin -a unstuff -in /tmp/upstream-listmonk -out /tmp/assets.zip \
    && mkdir /tmp/assets /out \
    && unzip -q /tmp/assets.zip -d /tmp/assets \
    && cd /tmp/assets \
    && /tmp/stuffbin -a stuff -in /tmp/listmonk -out /out/listmonk ./*

FROM docker.io/library/alpine:3.25.0@sha256:69447917796609cfd4bc55d0e4989e311549510ca3c5ee4eb768e25dce5f78bc AS runtime
LABEL org.opencontainers.image.title="Listmonk para zocate.li" \
      org.opencontainers.image.description="Listmonk v6.2.0 recompilado com dependencias de seguranca atualizadas" \
      org.opencontainers.image.source="https://github.com/lzocateli/containers" \
      org.opencontainers.image.documentation="https://github.com/lzocateli/containers/tree/main/blog-listmonk" \
      org.opencontainers.image.url="https://listmonk.app/" \
      org.opencontainers.image.version="6.2.0-v2"

ENV TZ=America/Sao_Paulo
RUN apk upgrade --no-cache \
    && apk add --no-cache ca-certificates shadow su-exec tzdata \
    && ln -snf "/usr/share/zoneinfo/$TZ" /etc/localtime \
    && printf '%s\n' "$TZ" > /etc/timezone

WORKDIR /listmonk
COPY --from=upstream /usr/local/bin/docker-entrypoint.sh /usr/local/bin/
COPY --from=build /out/listmonk /listmonk/listmonk
COPY --from=build /src/LICENSE /usr/share/licenses/listmonk/LICENSE
COPY config.toml /listmonk/config.toml

# O entrypoint upstream precisa de root para preparar PUID/PGID antes de executar a aplicação.
USER root
EXPOSE 9000
ENTRYPOINT ["docker-entrypoint.sh"]
CMD ["./listmonk"]
