# syntax=docker/dockerfile:1

# Alertmanager 0.35.1 recompilado com golang.org/x/net corrigido (CVE-2026-78661).
# A UI vem pronta do asset oficial alertmanager-web-ui-0.35.1.tar.gz.
FROM docker.io/library/golang:1.27-alpine@sha256:116c17d8c68fa18fe4d06e6701246279c4640780f2b45d91282fa33b3bc8e3b1 AS build
ENV CGO_ENABLED=0 \
    GOTOOLCHAIN=local
WORKDIR /src

ADD --checksum=sha256:6522f9e6966114e8018ac0c2f2f7d9ccdfc955ed1d263af9e38016409419309e \
    https://codeload.github.com/prometheus/alertmanager/tar.gz/refs/tags/v0.35.1 /tmp/alertmanager.tar.gz
ADD --checksum=sha256:c1d5fc13bcfe8acac52993ce77378f60507c04a933182feb99524f948d6b1dd4 \
    https://github.com/prometheus/alertmanager/releases/download/v0.35.1/alertmanager-web-ui-0.35.1.tar.gz /tmp/web-ui.tar.gz

RUN tar -xzf /tmp/alertmanager.tar.gz --strip-components=1 \
    && tar -xzf /tmp/web-ui.tar.gz -C ui/app \
    && test -f ui/app/dist/elm/index.html.gz \
    && test -f ui/app/dist/mantine/index.html.gz

ARG VERSION_PKG=github.com/prometheus/common/version
RUN go mod edit -require=golang.org/x/net@v0.62.0 \
    && go mod tidy \
    && go mod verify \
    && for bin in alertmanager amtool; do \
        go build -mod=readonly -trimpath -tags "netgo timetzdata" \
            -ldflags="-s -w \
                -X ${VERSION_PKG}.Version=0.35.1 \
                -X ${VERSION_PKG}.Revision=v0.35.1-lzocateli-v1 \
                -X ${VERSION_PKG}.Branch=HEAD \
                -X ${VERSION_PKG}.BuildUser=lzocateli/containers" \
            -o "/out/${bin}" "./cmd/${bin}"; \
    done

# prom/alertmanager:v0.35.1
FROM docker.io/prom/alertmanager@sha256:4e3d029e69c7f61dd53a2b31a3dc427a2b81736cffca185c0854075e07969e36
LABEL org.opencontainers.image.title="lzocateli/alertmanager" \
      org.opencontainers.image.description="Alertmanager 0.35.1 recompilado com dependencias de seguranca atualizadas e tzdata embutido" \
      org.opencontainers.image.source="https://github.com/lzocateli/containers" \
      org.opencontainers.image.documentation="https://github.com/lzocateli/containers/tree/main/alertmanager" \
      org.opencontainers.image.url="https://github.com/prometheus/alertmanager" \
      org.opencontainers.image.version="0.35.1-v1"

COPY --from=build /out/alertmanager /bin/alertmanager
COPY --from=build /out/amtool /bin/amtool
USER 65534:65534
