FROM listmonk/listmonk:v6.2.0@sha256:3089042a786beddb096410da3818b98ce9fe35bdc0a4ad4550f92be674b17291 AS upstream

FROM golang:1.26.12-alpine@sha256:a413fa9a8bae6e26af1a4dd481cb0bad8ed842fc9570aeaf0fc92db5b760b68d AS build
ENV CGO_ENABLED=0 \
    GOTOOLCHAIN=local
WORKDIR /src

ADD --checksum=sha256:52119464c87ed71a60d46f7097ddb304967d344fc1954769388a1e2d764b659b \
    https://codeload.github.com/knadh/listmonk/tar.gz/ef0a75872463f10a4848af6c547d1c057405453a /tmp/listmonk.tar.gz
COPY --from=upstream /listmonk/listmonk /tmp/upstream-listmonk

RUN tar -xzf /tmp/listmonk.tar.gz --strip-components=1 \
    && go get github.com/go-jose/go-jose/v4@v4.1.6 \
        github.com/labstack/echo/v4@v4.16.1 \
        golang.org/x/crypto@v0.58.0 \
        golang.org/x/image@v0.45.0 \
        golang.org/x/mod@v0.41.0 \
        golang.org/x/net@v0.62.0 \
        golang.org/x/text@v0.43.0 \
    && go mod verify \
    && go build -mod=readonly -trimpath \
        -ldflags="-s -w -X main.versionString=v6.2.0 -X 'main.buildString=v6.2.0 (6.2.0-v1)'" \
        -o /tmp/listmonk ./cmd

# Preserve os assets da mesma release upstream, sem reutilizar o binário Go vulnerável.
RUN go install github.com/knadh/stuffbin/stuffbin@v1.3.0 \
    && stuffbin -a unstuff -in /tmp/upstream-listmonk -out /tmp/assets.zip \
    && mkdir /tmp/assets /out \
    && unzip -q /tmp/assets.zip -d /tmp/assets \
    && cd /tmp/assets \
    && stuffbin -a stuff -in /tmp/listmonk -out /out/listmonk *

FROM alpine:3.24.3@sha256:c26612752c78b18faacd63c7d50f4592c2e7b0f25e0e20e82bd74e465c57ab0d AS runtime
LABEL org.opencontainers.image.title="Listmonk para zocate.li" \
      org.opencontainers.image.description="Listmonk v6.2.0 recompilado com dependencias de seguranca atualizadas" \
      org.opencontainers.image.source="https://github.com/lzocateli/containers" \
      org.opencontainers.image.documentation="https://github.com/lzocateli/containers/tree/main/blog-listmonk" \
      org.opencontainers.image.url="https://listmonk.app/" \
      org.opencontainers.image.version="6.2.0-v1"

ENV TZ=America/Sao_Paulo
RUN apk upgrade --no-cache \
    && apk add --no-cache ca-certificates tzdata shadow su-exec \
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
