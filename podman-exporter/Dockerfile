FROM docker.io/library/golang:1.27.5-alpine@sha256:116c17d8c68fa18fe4d06e6701246279c4640780f2b45d91282fa33b3bc8e3b1 AS build
ENV CGO_ENABLED=0 \
    GOTOOLCHAIN=local
WORKDIR /src

ADD --checksum=sha256:8e72f21c4737ef08d7c7b5173fc7707d9ddc9e6127ce837f98c3f197e54cd4b6 \
    https://codeload.github.com/containers/prometheus-podman-exporter/tar.gz/dafd81078ef7651bd541234adb2dd59216f19235 /tmp/exporter.tar.gz
RUN tar -xzf /tmp/exporter.tar.gz --strip-components=1 \
    && rm -rf vendor
# go.mod/go.sum locais atualizam podman/v5, grpc e x/net sem alterar o código upstream.
COPY go.mod go.sum ./

ARG EXPORTER_PKG=github.com/containers/prometheus-podman-exporter/cmd

RUN go mod download \
    && go mod verify \
    && go build -mod=readonly -trimpath --tags "remote containers_image_openpgp" \
        -ldflags="-s -w \
            -X '${EXPORTER_PKG}.buildVersion=1.21.2' \
            -X '${EXPORTER_PKG}.buildRevision=dafd810' \
            -X '${EXPORTER_PKG}.buildBranch=v1.21.2-v3'" \
        -o /out/podman_exporter .

FROM quay.io/prometheus/busybox:latest@sha256:a3618cb2702020e4b692e9fd8df32e1bb1aceb3dbd2d2035fa9a99d337e92aa5
LABEL org.opencontainers.image.title="Prometheus Podman exporter para o homelab" \
      org.opencontainers.image.description="prometheus-podman-exporter v1.21.2 recompilado com dependencias de seguranca atualizadas" \
      org.opencontainers.image.source="https://github.com/lzocateli/containers" \
      org.opencontainers.image.documentation="https://github.com/lzocateli/containers/tree/main/podman-exporter" \
      org.opencontainers.image.url="https://github.com/containers/prometheus-podman-exporter" \
      org.opencontainers.image.version="1.21.2-v3"

COPY --from=build /out/podman_exporter /bin/podman_exporter
COPY --from=build /src/LICENSE /usr/share/licenses/prometheus-podman-exporter/LICENSE

EXPOSE 9882
USER nobody
ENTRYPOINT ["/bin/podman_exporter"]
