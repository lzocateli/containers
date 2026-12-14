<!--
SPDX-FileCopyrightText: 2024 Lincoln Zocateli
SPDX-License-Identifier: MIT
-->

# unpoller

![Docker Hub](https://img.shields.io/badge/image-lzocateli%2Funpoller-2496ED?logo=docker&logoColor=white)
![Version](https://img.shields.io/badge/version-5.12.0--v1-2E7D32)
![Base](https://img.shields.io/badge/base-ghcr.io%2Funpoller%2Funpoller%3Av5.12.0-555555?logo=docker&logoColor=white)
![Platforms](https://img.shields.io/badge/platforms-linux%2Famd64-607D8B)
![Repository code license](https://img.shields.io/badge/repository_code-MIT-1565C0)
![Build](https://img.shields.io/badge/build-validado-success)

UniFi Poller 5.12.0 oficial, fixado por digest, para exportar métricas do UniFi Network 10.x ao Prometheus.

## Referência da imagem

| Item | Valor |
| --- | --- |
| Imagem | `lzocateli/unpoller:5.12.0-v1` |
| Imagem base | `ghcr.io/unpoller/unpoller:v5.12.0` (fixada por digest) |
| Plataformas | `linux/amd64` |
| Usuário padrão | `65534:65534` (`nobody`) |
| Entry point | `/usr/bin/unpoller` |
| Porta | `9130/tcp` |
| Código-fonte | `https://github.com/lzocateli/containers/tree/main/unpoller` |
| Upstream | `https://github.com/unpoller/unpoller` |

## Início rápido

```bash
docker run -d --name unpoller -p 9130:9130 \
  -v "$PWD/unpoller:/etc/unpoller:ro" --env-file unpoller.env \
  lzocateli/unpoller:5.12.0-v1
```

## Configuração

### Persistência e mounts

| Caminho no contêiner | Modo | Conteúdo | Backup necessário |
| --- | --- | --- | --- |
| `/etc/unpoller` | `ro` | `up.conf` | Sim (no Git, sem senha) |

### Secrets

Nunca grave senhas, tokens ou chaves na imagem ou no Git. Use env files ou arquivos montados somente leitura no host.

## Inicialização e ciclo de vida

Processo único em primeiro plano. Verifique a saúde com `GET http://<host>:9130/metrics`.

## Segurança

- Base oficial fixada por digest; atualize o digest a cada nova versão upstream.
- Em Podman rootless, mapeie volumes com `:z` ou `:Z` conforme o compartilhamento.
- A partir da v3, o UniFi Poller requer UniFi Network 10.x e alguns nomes de métricas mudaram; revise dashboards e alertas ao migrar da série 2.x.
- O `up.conf` deve ser legível por `nobody`. Mantenha a senha do usuário somente leitura em `UP_UNIFI_DEFAULT_PASS` no env file, fora do Git.

## Build local

```bash
docker build --pull --tag lzocateli/unpoller:5.12.0-v1 unpoller
```

## Tags e compatibilidade

| Tag | Mutabilidade | Uso recomendado |
| --- | --- | --- |
| `5.12.0-v1` | Imutável | Produção no homelab |

Novas versões upstream geram nova tag (`<versao>-v1`); mudanças só deste repositório incrementam o sufixo (`5.12.0-v2`).

## Validação

- `.gitignore` e `.dockerignore` presentes;
- análise do Dockerfile com BuildKit;
- inspeção de vulnerabilidades com `tools/scripts/scan-container-vulnerabilities.ps1 -ContextPath unpoller`.

## Publicação

Use **Actions > Publicar imagem de container > Run workflow** e informe:

- `context_path`: `unpoller`;
- `image_name`: `unpoller`;
- `image_tag`: `5.12.0-v1`;
- `dockerfile`: `Dockerfile`;
- `platforms`: `linux/amd64`.

## Operação

No homelab, o deploy usa os scripts `userapps/utils/rununpoller.sh` do repositório `lzocateli/monitoring`.

## Limitações conhecidas

- Nenhuma além das da imagem upstream.

## Licenças e fontes

| Componente | Versão | Licença | Fonte |
| --- | --- | --- | --- |
| Conteúdo original deste repositório | Atual | MIT | `https://github.com/lzocateli/containers` |
| unpoller | 5.12.0 | MIT | `https://github.com/unpoller/unpoller` |

O badge MIT descreve somente o conteúdo original deste repositório. A imagem inclui componentes de terceiros que permanecem sujeitos aos termos e avisos de suas fontes. Consulte a [política de licenciamento](https://github.com/lzocateli/containers/blob/main/LICENSING.md).

## Histórico de alterações

- `5.12.0-v1`: primeira versão neste repositório, com UniFi Poller 5.12.0 (antes: 2.15.4 no repositório `monitoring`).
