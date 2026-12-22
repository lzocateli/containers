# syntax=docker/dockerfile:1
FROM docker.io/library/golang:1.27-alpine@sha256:8a75a689dd0c842764e6df05ff6d8a06fd2c2824f3668352f747bef28e6b39fa AS build

ARG GITLEAKS_VERSION=v8.30.1
ARG X_CRYPTO_VERSION=v0.62.0
ARG X_TEXT_VERSION=v0.45.0
ARG KLAUSPOST_COMPRESS_VERSION=v1.21.0

WORKDIR /src

RUN apk add --no-cache git \
  && git clone --depth 1 --branch "${GITLEAKS_VERSION}" https://github.com/gitleaks/gitleaks.git . \
  && go get "golang.org/x/crypto@${X_CRYPTO_VERSION}" "golang.org/x/text@${X_TEXT_VERSION}" \
    "github.com/klauspost/compress@${KLAUSPOST_COMPRESS_VERSION}" \
  && go mod tidy \
  && CGO_ENABLED=0 go build -trimpath -ldflags="-s -w -X=github.com/zricethezav/gitleaks/v8/version.Version=${GITLEAKS_VERSION}" -o /out/gitleaks . \
  && apk del git

FROM docker.io/library/alpine:3.22@sha256:49340b346798875b5592e5d420241f2f9cfba5f47e62ebb1446a1b34734e898f AS runtime

# O comando `gitleaks git` executa `git log`; sem o git o scan de historico falha.
# safe.directory: o repositorio montado pertence ao usuario do host, nao ao root
# do container, e o git recusaria o clone por "dubious ownership".
RUN apk upgrade --no-cache \
  && apk add --no-cache git \
  && git config --system --add safe.directory '*'

COPY --from=build /out/gitleaks /usr/local/bin/gitleaks

LABEL org.opencontainers.image.title="lzocateli/gitleaks" \
  org.opencontainers.image.description="Gitleaks 8.30.1 para detectar secrets em arquivos, diffs e historico Git." \
  org.opencontainers.image.source="https://github.com/lzocateli/containers" \
  org.opencontainers.image.documentation="https://github.com/lzocateli/containers/tree/main/gitleaks" \
  org.opencontainers.image.url="https://github.com/lzocateli/containers/tree/main/gitleaks" \
  org.opencontainers.image.version="8.30.1-v1"

WORKDIR /repo

# root e contrato desta imagem: no modo `dir` com Docker rootful, um usuario
# comum nao leria arquivos 0600 do host (ex.: .env) e o scan os ignoraria. Com
# Podman rootless, root no container e o usuario do host. Monte o repo como `ro`.
USER root

ENTRYPOINT ["gitleaks"]
CMD ["version"]
