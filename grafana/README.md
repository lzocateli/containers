<!--
SPDX-FileCopyrightText: 2024 Lincoln Zocateli
SPDX-License-Identifier: MIT
-->

# grafana

![Docker Hub](https://img.shields.io/badge/image-lzocateli%2Fgrafana-2496ED?logo=docker&logoColor=white)
![Version](https://img.shields.io/badge/version-13.4.0--v1-2E7D32)
![Base](https://img.shields.io/badge/base-grafana%2Fgrafana%3A13.4.0-555555?logo=docker&logoColor=white)
![Platforms](https://img.shields.io/badge/platforms-linux%2Famd64-607D8B)
![Repository code license](https://img.shields.io/badge/repository_code-MIT-1565C0)
![Build](https://img.shields.io/badge/build-validado-success)

Grafana 13.4.0 oficial (variante Alpine), fixada por digest, com `apk upgrade` no build para corrigir OpenSSL e BusyBox.

## Referência da imagem

| Item | Valor |
| --- | --- |
| Imagem | `lzocateli/grafana:13.4.0-v1` |
| Imagem base | `grafana/grafana:13.4.0` (fixada por digest) |
| Plataformas | `linux/amd64` |
| Usuário padrão | `472` |
| Entry point | `/run.sh` |
| Porta | `3000/tcp` |
| Código-fonte | `https://github.com/lzocateli/containers/tree/main/grafana` |
| Upstream | `https://github.com/grafana/grafana` |

## Início rápido

```bash
docker run -d --name grafana -p 3000:3000 --user 472:472 \
  -v grafana-data:/var/lib/grafana \
  lzocateli/grafana:13.4.0-v1
```

## Configuração

### Persistência e mounts

| Caminho no contêiner | Modo | Conteúdo | Backup necessário |
| --- | --- | --- | --- |
| `/etc/grafana/grafana.ini` | `ro` | Configuração | Sim (no Git) |
| `/etc/grafana/provisioning` | `ro` | Datasources e dashboards provisionados | Sim (no Git) |
| `/var/lib/grafana` | `rw` | Banco SQLite, plugins e sessões | Sim |

### Secrets

Nunca grave senhas, tokens ou chaves na imagem ou no Git. Use env files ou arquivos montados somente leitura no host.

## Inicialização e ciclo de vida

Processo único em primeiro plano. Verifique a saúde com `GET http://<host>:3000/api/health`.

## Segurança

- Base oficial fixada por digest; atualize o digest a cada nova versão upstream.
- Em Podman rootless, mapeie volumes com `:z` ou `:Z` conforme o compartilhamento.
- A variante anterior usava base Ubuntu; a Alpine tem menos vulnerabilidades. Plugins em `/var/lib/grafana/plugins` são binários Go estáticos e funcionam nas duas.
- Faça backup de `/var/lib/grafana` antes de atualizar: as migrações do banco são aplicadas na inicialização e não têm volta.

## Build local

```bash
docker build --pull --tag lzocateli/grafana:13.4.0-v1 grafana
```

## Tags e compatibilidade

| Tag | Mutabilidade | Uso recomendado |
| --- | --- | --- |
| `13.4.0-v1` | Imutável | Produção no homelab |

Novas versões upstream geram nova tag (`<versao>-v1`); mudanças só deste repositório incrementam o sufixo (`13.4.0-v2`).

## Validação

- `.gitignore` e `.dockerignore` presentes;
- análise do Dockerfile com BuildKit;
- inspeção de vulnerabilidades com `tools/scripts/scan-container-vulnerabilities.ps1 -ContextPath grafana`.

## Publicação

Use **Actions > Publicar imagem de container > Run workflow** e informe:

- `context_path`: `grafana`;
- `image_name`: `grafana`;
- `image_tag`: `13.4.0-v1`;
- `dockerfile`: `Dockerfile`;
- `platforms`: `linux/amd64`.

## Operação

No homelab, o deploy usa os scripts `userapps/utils/rungrafana.sh` do repositório `lzocateli/monitoring`.

## Limitações conhecidas

- Exceção documentada: CVE-2026-21728 e CVE-2026-28377 (HIGH) estão na biblioteca `github.com/grafana/tempo` compilada no binário do Grafana. Nenhum release do Grafana traz a correção; o datasource Tempo não é usado no homelab. Atualizar assim que houver release corrigido.

## Licenças e fontes

| Componente | Versão | Licença | Fonte |
| --- | --- | --- | --- |
| Conteúdo original deste repositório | Atual | MIT | `https://github.com/lzocateli/containers` |
| grafana | 13.4.0 | AGPL-3.0 | `https://github.com/grafana/grafana` |

O badge MIT descreve somente o conteúdo original deste repositório. A imagem inclui componentes de terceiros que permanecem sujeitos aos termos e avisos de suas fontes. Consulte a [política de licenciamento](https://github.com/lzocateli/containers/blob/main/LICENSING.md).

## Histórico de alterações

- `13.4.0-v1`: primeira versão neste repositório, com Grafana 13.4.0 Alpine (antes: `13.0.1-ubuntu` no repositório `monitoring`).
