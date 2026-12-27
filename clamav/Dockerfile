# syntax=docker/dockerfile:1

# docker.io/clamav/clamav:1.5.5-debian-unprivileged: variante oficial sem root (clamav 1000:1000),
# com clamd, freshclam e clamav-milter.
FROM docker.io/clamav/clamav@sha256:46eb6eaa5c37f92e472b9347090a5bb09f6d2ed57a0fce36af0843ddea98eddd

USER root
# Pacotes do Debian atualizados no build (correções de segurança publicadas depois da base).
RUN apt-get update \
  && apt-get upgrade -y --no-install-recommends \
  && rm -rf /var/lib/apt/lists/*

COPY --chown=root:root --chmod=0644 clamav-milter.conf /etc/clamav/clamav-milter.conf

USER 1000:1000

# Padrões para uma VPS sem swap:
# - milter ligado (o upstream o deixa desligado);
# - ConcurrentDatabaseReload no: a recarga das assinaturas não duplica a memória (~1,2 GiB a mais
#   por alguns segundos); durante a recarga o clamd pausa e o milter responde 4xx (OnFail Defer);
# - limites de varredura alinhados ao MaxFileSize do milter.
ENV CLAMAV_NO_MILTERD=false \
  CLAMD_CONF_ConcurrentDatabaseReload=no \
  CLAMD_CONF_StreamMaxLength=50M \
  CLAMD_CONF_MaxFileSize=50M \
  CLAMD_CONF_MaxScanSize=100M \
  FRESHCLAM_CONF_Checks=12

HEALTHCHECK --interval=60s --timeout=10s --start-period=600s --retries=3 \
  CMD ["/usr/local/bin/clamdcheck.sh"]

LABEL org.opencontainers.image.title="lzocateli/clamav" \
  org.opencontainers.image.description="ClamAV 1.5.5 oficial sem root com clamd, freshclam e clamav-milter ligado (porta 7357)." \
  org.opencontainers.image.source="https://github.com/lzocateli/containers" \
  org.opencontainers.image.documentation="https://github.com/lzocateli/containers/tree/main/clamav" \
  org.opencontainers.image.url="https://www.clamav.net" \
  org.opencontainers.image.licenses="GPL-2.0-only" \
  org.opencontainers.image.version="1.5.5-v1"
