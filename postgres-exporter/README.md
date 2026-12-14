<!--
SPDX-FileCopyrightText: 2024 Lincoln Zocateli
SPDX-License-Identifier: MIT
-->

# postgres-exporter

![Docker Hub](https://img.shields.io/badge/image-lzocateli%2Fpostgres--exporter-2496ED?logo=docker&logoColor=white)
![Version](https://img.shields.io/badge/version-0.21.1--v1-2E7D32)
![Base](https://img.shields.io/badge/base-quay.io%2Fprometheuscommunity%2Fpostgres--exporter%3Av0.21.1-555555?logo=docker&logoColor=white)
![Platforms](https://img.shields.io/badge/platforms-linux%2Famd64-607D8B)
![Repository code license](https://img.shields.io/badge/repository_code-MIT-1565C0)
![Build](https://img.shields.io/badge/build-validado-success)

PostgreSQL exporter 0.21.1 oficial, fixado por digest.

## Referência da imagem

| Item | Valor |
| --- | --- |
| Imagem | `lzocateli/postgres-exporter:0.21.1-v1` |
| Imagem base | `quay.io/prometheuscommunity/postgres-exporter:v0.21.1` (fixada por digest) |
| Plataformas | `linux/amd64` |
| Usuário padrão | `65534:65534` (`nobody`) |
| Entry point | `/bin/postgres_exporter` |
| Porta | `9187/tcp` |
| Código-fonte | `https://github.com/lzocateli/containers/tree/main/postgres-exporter` |
| Upstream | `https://github.com/prometheus-community/postgres_exporter` |

## Início rápido

```bash
docker run -d --name postgres-exporter -p 9187:9187 \
  -e DATA_SOURCE_URI="db:5432/postgres?sslmode=disable" \
  -e DATA_SOURCE_USER=postgres_exporter --env-file pg-exporter.env \
  lzocateli/postgres-exporter:0.21.1-v1
```

## Configuração

### Persistência e mounts

| Caminho no contêiner | Modo | Conteúdo | Backup necessário |
| --- | --- | --- | --- |
| `/etc/postgres-exporter/queries.yml` | `ro` | Consultas customizadas (opcional) | Sim (no Git) |

### Secrets

Nunca grave senhas, tokens ou chaves na imagem ou no Git. Use env files ou arquivos montados somente leitura no host.

## Inicialização e ciclo de vida

Processo único em primeiro plano. Verifique a saúde com `GET http://<host>:9187/metrics`.

## Segurança

- Base oficial fixada por digest; atualize o digest a cada nova versão upstream.
- Em Podman rootless, mapeie volumes com `:z` ou `:Z` conforme o compartilhamento.
- Use um usuário com o papel `pg_monitor`; mantenha a senha em `DATA_SOURCE_PASS` no env file, fora do Git.

## Build local

```bash
docker build --pull --tag lzocateli/postgres-exporter:0.21.1-v1 postgres-exporter
```

## Tags e compatibilidade

| Tag | Mutabilidade | Uso recomendado |
| --- | --- | --- |
| `0.21.1-v1` | Imutável | Produção no homelab |

Novas versões upstream geram nova tag (`<versao>-v1`); mudanças só deste repositório incrementam o sufixo (`0.21.1-v2`).

## Validação

- `.gitignore` e `.dockerignore` presentes;
- análise do Dockerfile com BuildKit;
- inspeção de vulnerabilidades com `tools/scripts/scan-container-vulnerabilities.ps1 -ContextPath postgres-exporter`.

## Publicação

Use **Actions > Publicar imagem de container > Run workflow** e informe:

- `context_path`: `postgres-exporter`;
- `image_name`: `postgres-exporter`;
- `image_tag`: `0.21.1-v1`;
- `dockerfile`: `Dockerfile`;
- `platforms`: `linux/amd64`.

## Operação

No homelab, o deploy usa os scripts `userapps/utils/runpostgres-exporter.sh` do repositório `lzocateli/monitoring`.

## Limitações conhecidas

- Nenhuma além das da imagem upstream.

## Licenças e fontes

| Componente | Versão | Licença | Fonte |
| --- | --- | --- | --- |
| Conteúdo original deste repositório | Atual | MIT | `https://github.com/lzocateli/containers` |
| postgres-exporter | 0.21.1 | Apache-2.0 | `https://github.com/prometheus-community/postgres_exporter` |

O badge MIT descreve somente o conteúdo original deste repositório. A imagem inclui componentes de terceiros que permanecem sujeitos aos termos e avisos de suas fontes. Consulte a [política de licenciamento](https://github.com/lzocateli/containers/blob/main/LICENSING.md).

## Histórico de alterações

- `0.21.1-v1`: primeira versão neste repositório, com postgres exporter 0.21.1.
