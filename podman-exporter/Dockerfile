FROM golang:1.26.12-alpine@sha256:a413fa9a8bae6e26af1a4dd481cb0bad8ed842fc9570aeaf0fc92db5b760b68d AS build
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
            -X '${EXPORTER_PKG}.buildBranch=v1.21.2-v1'" \
        -o /out/podman_exporter .

FROM quay.io/prometheus/busybox:latest@sha256:d3412f772be30402dfdb73aa851df04685c3212a64145f4fc3efed8ed6b060e2
LABEL org.opencontainers.image.title="Prometheus Podman exporter para o homelab" \
      org.opencontainers.image.description="prometheus-podman-exporter v1.21.2 recompilado com dependencias de seguranca atualizadas" \
      org.opencontainers.image.source="https://github.com/lzocateli/containers" \
      org.opencontainers.image.documentation="https://github.com/lzocateli/containers/tree/main/podman-exporter" \
      org.opencontainers.image.url="https://github.com/containers/prometheus-podman-exporter" \
      org.opencontainers.image.version="1.21.2-v1"

COPY --from=build /out/podman_exporter /bin/podman_exporter
COPY --from=build /src/LICENSE /usr/share/licenses/prometheus-podman-exporter/LICENSE

EXPOSE 9882
USER nobody
ENTRYPOINT ["/bin/podman_exporter"]
