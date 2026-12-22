# syntax=docker/dockerfile:1

FROM docker.io/certbot/dns-cloudflare:v5.11.0

ARG IMAGE_VERSION="5.11.0-v1"

LABEL org.opencontainers.image.title="lzocateli/certbot-dns-cloudflare" \
	org.opencontainers.image.description="Certbot com plugin DNS Cloudflare para emissão e renovação de certificados Let's Encrypt via desafio DNS-01." \
	org.opencontainers.image.source="https://github.com/lzocateli/containers" \
	org.opencontainers.image.documentation="https://github.com/lzocateli/containers/tree/main/certbot" \
	org.opencontainers.image.url="https://github.com/lzocateli/containers/tree/main/certbot" \
	org.opencontainers.image.version="${IMAGE_VERSION}"

# Aplica correções do Alpine publicadas após a base (ex.: busybox) e remove o pip,
# que não é usado em runtime e embute pkg_resources do setuptools 70.3.0 (CVE-2025-47273).
RUN apk upgrade --no-cache \
	&& python3 -m pip uninstall --yes --root-user-action=ignore pip
