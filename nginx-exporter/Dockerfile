# syntax=docker/dockerfile:1

# nginx/nginx-prometheus-exporter:1.5.4 (binário oficial, fixado por digest)
FROM docker.io/nginx/nginx-prometheus-exporter@sha256:a29a3292b9b539cdc21fae4d7d143fa337341e5891fd619c328086850b85cfbc AS upstream

# A imagem oficial é distroless (só o binário): sem shell nem wget, nenhum healthcheck
# roda dentro dela. A base busybox do Prometheus (a mesma do podman-exporter) traz
# /bin/wget para o healthcheck do Quadlet.
FROM quay.io/prometheus/busybox:latest@sha256:a3618cb2702020e4b692e9fd8df32e1bb1aceb3dbd2d2035fa9a99d337e92aa5
LABEL org.opencontainers.image.title="lzocateli/nginx-exporter" \
      org.opencontainers.image.description="NGINX Prometheus exporter 1.5.4 oficial sobre busybox (wget para healthcheck)" \
      org.opencontainers.image.source="https://github.com/lzocateli/containers" \
      org.opencontainers.image.documentation="https://github.com/lzocateli/containers/tree/main/nginx-exporter" \
      org.opencontainers.image.url="https://github.com/nginx/nginx-prometheus-exporter" \
      org.opencontainers.image.version="1.5.4-v2"

COPY --from=upstream /usr/bin/nginx-prometheus-exporter /usr/bin/nginx-prometheus-exporter

EXPOSE 9113
USER 1001:1001
ENTRYPOINT ["/usr/bin/nginx-prometheus-exporter"]
