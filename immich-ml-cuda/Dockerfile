# syntax=docker/dockerfile:1
FROM ghcr.io/immich-app/immich-machine-learning:v3.2.4-cuda@sha256:b9fdebfe7f07ff71f77e9d67d509d83c5e055da486a07c12080669c82a80c65e AS build

RUN /opt/venv/bin/python -m ensurepip \
  && /opt/venv/bin/python -m pip install --no-cache-dir --no-deps --only-binary=:all: --target /tmp/py-patch \
    'anyio==4.14.2' 'certifi==2026.10.18' 'pillow==13.0.0' \
  && test -f /tmp/py-patch/anyio-4.14.2.dist-info/METADATA \
  && test -f /tmp/py-patch/certifi-2026.10.18.dist-info/METADATA \
  && test -f /tmp/py-patch/pillow-13.0.0.dist-info/METADATA

FROM ghcr.io/immich-app/immich-machine-learning:v3.2.4-cuda@sha256:b9fdebfe7f07ff71f77e9d67d509d83c5e055da486a07c12080669c82a80c65e AS runtime

RUN apt-get update \
  && apt-get install -y --no-install-recommends --only-upgrade perl-base \
  && rm -rf /var/lib/apt/lists/* \
  && cd /opt/venv/lib/python3.11/site-packages \
  && rm -rf anyio anyio-4.2.0.dist-info certifi certifi-2025.11.12.dist-info PIL pillow.libs pillow-12.3.0.dist-info

# AnyIO, certifi (CVE-2026-144304) e Pillow (5 CVEs críticas da 12.3.0) do estágio de build, sem pip novo.
COPY --from=build /tmp/py-patch/ /opt/venv/lib/python3.11/site-packages/

# Sem root: o ML só grava em /cache (modelos e HF_HOME=/cache/hf-cache). Quem monta /cache de fora
# precisa dar o diretório a 10001 (no Podman rootless, a opção de volume :U).
RUN groupadd --system --gid 10001 immich \
  && useradd --system --uid 10001 --gid 10001 --home-dir /cache --no-create-home --shell /usr/sbin/nologin immich \
  && install -d -o 10001 -g 10001 -m 0750 /cache

USER 10001:10001

LABEL org.opencontainers.image.title="lzocateli/immich-ml-cuda" \
  org.opencontainers.image.description="Machine learning Immich v3.2.4 (CUDA 12.2, onnxruntime-gpu) com AnyIO 4.14.2 para a vm-immich." \
  org.opencontainers.image.source="https://github.com/lzocateli/containers" \
  org.opencontainers.image.documentation="https://github.com/lzocateli/containers/tree/main/immich-ml-cuda" \
  org.opencontainers.image.url="https://github.com/lzocateli/containers/tree/main/immich-ml-cuda" \
  org.opencontainers.image.version="v3.2.4-v1"
