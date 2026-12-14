<!--
SPDX-FileCopyrightText: 2024 Lincoln Zocateli
SPDX-License-Identifier: MIT
-->

# prometheus

![Docker Hub](https://img.shields.io/badge/image-lzocateli%2Fprometheus-2496ED?logo=docker&logoColor=white)
![Version](https://img.shields.io/badge/version-3.17.0--v1-2E7D32)
![Base](https://img.shields.io/badge/base-prom%2Fprometheus%3Av3.17.0-555555?logo=docker&logoColor=white)
![Platforms](https://img.shields.io/badge/platforms-linux%2Famd64-607D8B)
![Repository code license](https://img.shields.io/badge/repository_code-MIT-1565C0)
![Build](https://img.shields.io/badge/build-validado-success)

Servidor Prometheus 3.17.0 oficial, fixado por digest. Não altera binários nem configuração da imagem base; apenas fixa a origem e o usuário `nobody`.

## Referência da imagem

| Item | Valor |
| --- | --- |
| Imagem | `lzocateli/prometheus:3.17.0-v1` |
| Imagem base | `prom/prometheus:v3.17.0` (fixada por digest) |
| Plataformas | `linux/amd64` |
| Usuário padrão | `65534:65534` (`nobody`) |
| Entry point | `/bin/prometheus` |
| Porta | `9090/tcp` |
| Código-fonte | `https://github.com/lzocateli/containers/tree/main/prometheus` |
| Upstream | `https://github.com/prometheus/prometheus` |

## Início rápido

```bash
docker run -d --name prometheus -p 9090:9090 \
  -v "$PWD/prometheus:/etc/prometheus:ro" \
  -v prometheus-data:/prometheus \
  lzocateli/prometheus:3.17.0-v1 \
  --config.file=/etc/prometheus/prometheus.yml --storage.tsdb.path=/prometheus
```

## Configuração

### Persistência e mounts

| Caminho no contêiner | Modo | Conteúdo | Backup necessário |
| --- | --- | --- | --- |
| `/etc/prometheus` | `ro` | `prometheus.yml`, regras e `web.yml` | Sim (no Git) |
| `/prometheus` | `rw` | TSDB | Opcional |

### Secrets

Nunca grave senhas, tokens ou chaves na imagem ou no Git. Use env files ou arquivos montados somente leitura no host.

## Inicialização e ciclo de vida

Processo único em primeiro plano. Verifique a saúde com `GET http://<host>:9090/-/healthy`.

## Segurança

- Base oficial fixada por digest; atualize o digest a cada nova versão upstream.
- Em Podman rootless, mapeie volumes com `:z` ou `:Z` conforme o compartilhamento.
- O diretório da TSDB precisa pertencer a `65534:65534`. Em Podman rootless, ajuste com `podman unshare chown -R 65534:65534 <dir>`.
- Os diretórios `consoles` e `console_libraries` não existem no Prometheus 3; não use as flags `--web.console.*`.

## Build local

```bash
docker build --pull --tag lzocateli/prometheus:3.17.0-v1 prometheus
```

## Tags e compatibilidade

| Tag | Mutabilidade | Uso recomendado |
| --- | --- | --- |
| `3.17.0-v1` | Imutável | Produção no homelab |

Novas versões upstream geram nova tag (`<versao>-v1`); mudanças só deste repositório incrementam o sufixo (`3.17.0-v2`).

## Validação

- `.gitignore` e `.dockerignore` presentes;
- análise do Dockerfile com BuildKit;
- inspeção de vulnerabilidades com `tools/scripts/scan-container-vulnerabilities.ps1 -ContextPath prometheus`.

## Publicação

Use **Actions > Publicar imagem de container > Run workflow** e informe:

- `context_path`: `prometheus`;
- `image_name`: `prometheus`;
- `image_tag`: `3.17.0-v1`;
- `dockerfile`: `Dockerfile`;
- `platforms`: `linux/amd64`.

## Operação

No homelab, o deploy usa os scripts `userapps/utils/runprometheus.sh` do repositório `lzocateli/monitoring`.

## Limitações conhecidas

- Nenhuma além das da imagem upstream.

## Licenças e fontes

| Componente | Versão | Licença | Fonte |
| --- | --- | --- | --- |
| Conteúdo original deste repositório | Atual | MIT | `https://github.com/lzocateli/containers` |
| prometheus | 3.17.0 | Apache-2.0 | `https://github.com/prometheus/prometheus` |

O badge MIT descreve somente o conteúdo original deste repositório. A imagem inclui componentes de terceiros que permanecem sujeitos aos termos e avisos de suas fontes. Consulte a [política de licenciamento](https://github.com/lzocateli/containers/blob/main/LICENSING.md).

## Histórico de alterações

- `3.17.0-v1`: primeira versão neste repositório, com Prometheus 3.17.0 oficial (antes: build próprio em Ubuntu no repositório `monitoring`).
