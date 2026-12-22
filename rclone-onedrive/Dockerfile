# syntax=docker/dockerfile:1
# Versao estavel fixada por digest (antes: tag mutavel master).
FROM docker.io/rclone/rclone:1.76.1@sha256:62dae32d3bf7a5d665b6bdb184ae8a154f94a4ef3481de0172d9f25768166134

LABEL org.opencontainers.image.title="lzocateli/rclone-onedrive" \
  org.opencontainers.image.description="rclone com cron para backup agendado no OneDrive." \
  org.opencontainers.image.source="https://github.com/lzocateli/containers" \
  org.opencontainers.image.documentation="https://github.com/lzocateli/containers/tree/main/rclone-onedrive" \
  org.opencontainers.image.url="https://github.com/lzocateli/containers/tree/main/rclone-onedrive" \
  org.opencontainers.image.version="1.76.1-v1"

ARG TZ=America/Sao_Paulo
RUN ln -snf /usr/share/zoneinfo/$TZ /etc/localtime && echo $TZ >/etc/timezone

# apk upgrade: pacotes do sistema com correcoes publicadas depois da base fixada.
RUN apk upgrade --no-cache \
    && apk add --no-cache --no-interactive openrc cronie python3 py3-pip

ENV LOG_FILE_NAME=bkp

RUN mkdir -p /userapps/utils
COPY --chmod=771 backup.sh /userapps/utils/
COPY --chmod=771 start.sh /userapps/utils/
COPY --chmod=771 proxima_execucao.py /userapps/utils/
COPY cronjobs /etc/crontabs/root
COPY requirements.txt /tmp/requirements.txt

RUN python3 -m venv /userapps/utils/venv \
    && /userapps/utils/venv/bin/pip install --no-cache-dir --upgrade pip \
    && /userapps/utils/venv/bin/pip install --no-cache-dir -r /tmp/requirements.txt

ENV PATH="/userapps/utils/venv/bin:$PATH"

ENTRYPOINT ["/bin/sh", "/userapps/utils/start.sh"]
