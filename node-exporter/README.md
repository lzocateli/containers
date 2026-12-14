<!--
SPDX-FileCopyrightText: 2024 Lincoln Zocateli
SPDX-License-Identifier: MIT
-->

# node-exporter

![Docker Hub](https://img.shields.io/badge/image-lzocateli%2Fnode--exporter-2496ED?logo=docker&logoColor=white)
![Version](https://img.shields.io/badge/version-1.13.1--v1-2E7D32)
![Base](https://img.shields.io/badge/base-quay.io%2Fprometheus%2Fnode--exporter%3Av1.13.1-555555?logo=docker&logoColor=white)
![Platforms](https://img.shields.io/badge/platforms-linux%2Famd64-607D8B)
![Repository code license](https://img.shields.io/badge/repository_code-MIT-1565C0)
![Build](https://img.shields.io/badge/build-validado-success)

Node exporter 1.13.1 oficial, fixado por digest, para todos os hosts Linux do homelab.

## Referência da imagem

| Item | Valor |
| --- | --- |
| Imagem | `lzocateli/node-exporter:1.13.1-v1` |
| Imagem base | `quay.io/prometheus/node-exporter:v1.13.1` (fixada por digest) |
| Plataformas | `linux/amd64` |
| Usuário padrão | `65534:65534` (`nobody`) |
| Entry point | `/bin/node_exporter` |
| Porta | `9100/tcp` |
| Código-fonte | `https://github.com/lzocateli/containers/tree/main/node-exporter` |
| Upstream | `https://github.com/prometheus/node_exporter` |

## Início rápido

```bash
docker run -d --name node-exporter --network host --pid host \
  -v /:/host:ro,rslave \
  lzocateli/node-exporter:1.13.1-v1 --path.rootfs=/host
```

## Configuração

### Persistência e mounts

| Caminho no contêiner | Modo | Conteúdo | Backup necessário |
| --- | --- | --- | --- |
| `/etc/node_exporter/web.yml` | `ro` | TLS/basic auth opcional | Sim (sem segredo) |
| `/etc/node_exporter/textfile_collector` | `ro` | Métricas `.prom` do textfile collector | Não |

### Secrets

Nunca grave senhas, tokens ou chaves na imagem ou no Git. Use env files ou arquivos montados somente leitura no host.

## Inicialização e ciclo de vida

Processo único em primeiro plano. Verifique a saúde com `GET http://<host>:9100/metrics`.

## Segurança

- Base oficial fixada por digest; atualize o digest a cada nova versão upstream.
- Em Podman rootless, mapeie volumes com `:z` ou `:Z` conforme o compartilhamento.
- Use `--network host`; com `--pid host` e `/:/host` as métricas refletem o host, não o contêiner.

## Build local

```bash
docker build --pull --tag lzocateli/node-exporter:1.13.1-v1 node-exporter
```

## Tags e compatibilidade

| Tag | Mutabilidade | Uso recomendado |
| --- | --- | --- |
| `1.13.1-v1` | Imutável | Produção no homelab |

Novas versões upstream geram nova tag (`<versao>-v1`); mudanças só deste repositório incrementam o sufixo (`1.13.1-v2`).

## Validação

- `.gitignore` e `.dockerignore` presentes;
- análise do Dockerfile com BuildKit;
- inspeção de vulnerabilidades com `tools/scripts/scan-container-vulnerabilities.ps1 -ContextPath node-exporter`.

## Publicação

Use **Actions > Publicar imagem de container > Run workflow** e informe:

- `context_path`: `node-exporter`;
- `image_name`: `node-exporter`;
- `image_tag`: `1.13.1-v1`;
- `dockerfile`: `Dockerfile`;
- `platforms`: `linux/amd64`.

## Operação

No homelab, o deploy usa os scripts `userapps/utils/runnode-exporter.sh` do repositório `lzocateli/monitoring`.

## Limitações conhecidas

- Nenhuma além das da imagem upstream.

## Licenças e fontes

| Componente | Versão | Licença | Fonte |
| --- | --- | --- | --- |
| Conteúdo original deste repositório | Atual | MIT | `https://github.com/lzocateli/containers` |
| node-exporter | 1.13.1 | Apache-2.0 | `https://github.com/prometheus/node_exporter` |

O badge MIT descreve somente o conteúdo original deste repositório. A imagem inclui componentes de terceiros que permanecem sujeitos aos termos e avisos de suas fontes. Consulte a [política de licenciamento](https://github.com/lzocateli/containers/blob/main/LICENSING.md).

## Histórico de alterações

- `1.13.1-v1`: primeira versão neste repositório, com node exporter 1.13.1.
