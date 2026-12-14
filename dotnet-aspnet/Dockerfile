# syntax=docker/dockerfile:1

FROM mcr.microsoft.com/dotnet/aspnet:10.0.16-noble@sha256:db6fcdd710c211641d62440426fc18c60a374901a3d50a9861efb033d09dfd5c AS runtime

ARG IMAGE_VERSION="10.0.16-noble-v2"

LABEL org.opencontainers.image.title="lzocateli/dotnet-aspnet" \
	org.opencontainers.image.description="Runtime ASP.NET Core 10 em Ubuntu Noble para aplicações em contêineres produtivos." \
	org.opencontainers.image.source="https://github.com/lzocateli/containers" \
	org.opencontainers.image.documentation="https://github.com/lzocateli/containers/tree/main/dotnet-aspnet" \
	org.opencontainers.image.url="https://github.com/lzocateli/containers/tree/main/dotnet-aspnet" \
	org.opencontainers.image.version="${IMAGE_VERSION}"

# libc6/libc-bin da base têm a CVE-2026-136270 (HIGH); corrigida em 2.39-0ubuntu8.13.
RUN apt-get update \
	&& apt-get install --yes --no-install-recommends --only-upgrade libc6 libc-bin \
	&& rm -rf /var/lib/apt/lists/* \
	&& install --directory --owner="${APP_UID}" --group="${APP_UID}" /app

WORKDIR /app

EXPOSE 8080

USER ${APP_UID}:${APP_UID}

ENTRYPOINT ["dotnet"]
CMD ["--info"]
