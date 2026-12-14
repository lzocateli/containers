<!--
SPDX-FileCopyrightText: 2024 Lincoln Zocateli
SPDX-License-Identifier: MIT
-->

# alertmanager

![Docker Hub](https://img.shields.io/badge/image-lzocateli%2Falertmanager-2496ED?logo=docker&logoColor=white)
![Version](https://img.shields.io/badge/version-0.35.1--v1-2E7D32)
![Base](https://img.shields.io/badge/base-prom%2Falertmanager%3Av0.35.1-555555?logo=docker&logoColor=white)
![Platforms](https://img.shields.io/badge/platforms-linux%2Famd64-607D8B)
![Repository code license](https://img.shields.io/badge/repository_code-MIT-1565C0)
![Build](https://img.shields.io/badge/build-validado-success)

Alertmanager 0.35.1 recompilado do código da release com `golang.org/x/net` 0.62.0 (corrige CVE-2026-78661) e `tzdata` embutido, para que `TZ` funcione. A UI vem do asset oficial `alertmanager-web-ui-0.35.1.tar.gz`, verificado por checksum.

## Referência da imagem

| Item | Valor |
| --- | --- |
| Imagem | `lzocateli/alertmanager:0.35.1-v1` |
| Imagem base | `prom/alertmanager:v0.35.1` (fixada por digest) |
| Plataformas | `linux/amd64` |
| Usuário padrão | `65534:65534` (`nobody`) |
| Entry point | `/bin/alertmanager` |
| Porta | `9093/tcp` |
| Código-fonte | `https://github.com/lzocateli/containers/tree/main/alertmanager` |
| Upstream | `https://github.com/prometheus/alertmanager` |

## Início rápido

```bash
docker run -d --name alertmanager -p 9093:9093 -e TZ=America/Sao_Paulo \
  -v "$PWD/alertmanager:/etc/alertmanager:ro" \
  -v alertmanager-data:/alertmanager \
  lzocateli/alertmanager:0.35.1-v1 \
  --config.file=/etc/alertmanager/alertmanager.yml --storage.path=/alertmanager
```

## Configuração

### Persistência e mounts

| Caminho no contêiner | Modo | Conteúdo | Backup necessário |
| --- | --- | --- | --- |
| `/etc/alertmanager` | `ro` | `alertmanager.yml` e templates | Sim (no Git) |
| `/alertmanager` | `rw` | Silences e notification log | Opcional |

### Secrets

Nunca grave senhas, tokens ou chaves na imagem ou no Git. Use env files ou arquivos montados somente leitura no host.

## Inicialização e ciclo de vida

Processo único em primeiro plano. Verifique a saúde com `GET http://<host>:9093/-/healthy`.

## Segurança

- Base oficial fixada por digest; atualize o digest a cada nova versão upstream.
- Em Podman rootless, mapeie volumes com `:z` ou `:Z` conforme o compartilhamento.
- O diretório de dados precisa pertencer a `65534:65534` (`podman unshare chown -R 65534:65534 <dir>` em Podman rootless).
- A 0.35 removeu `--enable-feature=auto-gomemlimit` (agora `--auto-gomemlimit`) e exige `name` nas saídas do eventrecorder.

## Build local

```bash
docker build --pull --tag lzocateli/alertmanager:0.35.1-v1 alertmanager
```

## Tags e compatibilidade

| Tag | Mutabilidade | Uso recomendado |
| --- | --- | --- |
| `0.35.1-v1` | Imutável | Produção no homelab |

Novas versões upstream geram nova tag (`<versao>-v1`); mudanças só deste repositório incrementam o sufixo (`0.35.1-v2`).

## Validação

- `.gitignore` e `.dockerignore` presentes;
- análise do Dockerfile com BuildKit;
- inspeção de vulnerabilidades com `tools/scripts/scan-container-vulnerabilities.ps1 -ContextPath alertmanager`.

## Publicação

Use **Actions > Publicar imagem de container > Run workflow** e informe:

- `context_path`: `alertmanager`;
- `image_name`: `alertmanager`;
- `image_tag`: `0.35.1-v1`;
- `dockerfile`: `Dockerfile`;
- `platforms`: `linux/amd64`.

## Operação

No homelab, o deploy usa os scripts `userapps/utils/runalertmanager.sh` do repositório `lzocateli/monitoring`.

## Limitações conhecidas

- Nenhuma além das da imagem upstream.

## Licenças e fontes

| Componente | Versão | Licença | Fonte |
| --- | --- | --- | --- |
| Conteúdo original deste repositório | Atual | MIT | `https://github.com/lzocateli/containers` |
| alertmanager | 0.35.1 | Apache-2.0 | `https://github.com/prometheus/alertmanager` |

O badge MIT descreve somente o conteúdo original deste repositório. A imagem inclui componentes de terceiros que permanecem sujeitos aos termos e avisos de suas fontes. Consulte a [política de licenciamento](https://github.com/lzocateli/containers/blob/main/LICENSING.md).

## Histórico de alterações

- `0.35.1-v1`: primeira versão neste repositório, recompilada com `x/net` 0.62.0 (antes: build próprio em Alpine no repositório `monitoring`).
