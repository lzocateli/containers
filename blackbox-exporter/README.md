<!--
SPDX-FileCopyrightText: 2024 Lincoln Zocateli
SPDX-License-Identifier: MIT
-->

# blackbox-exporter

![Docker Hub](https://img.shields.io/badge/image-lzocateli%2Fblackbox--exporter-2496ED?logo=docker&logoColor=white)
![Version](https://img.shields.io/badge/version-0.30.0--v1-2E7D32)
![Base](https://img.shields.io/badge/base-quay.io%2Fprometheus%2Fblackbox--exporter%3Av0.30.0-555555?logo=docker&logoColor=white)
![Platforms](https://img.shields.io/badge/platforms-linux%2Famd64-607D8B)
![Repository code license](https://img.shields.io/badge/repository_code-MIT-1565C0)
![Build](https://img.shields.io/badge/build-validado-success)

Blackbox exporter 0.30.0 oficial, fixado por digest, executando como `root` do contêiner para permitir sondas ICMP com `--cap-add=NET_RAW`.

## Referência da imagem

| Item | Valor |
| --- | --- |
| Imagem | `lzocateli/blackbox-exporter:0.30.0-v1` |
| Imagem base | `quay.io/prometheus/blackbox-exporter:v0.30.0` (fixada por digest) |
| Plataformas | `linux/amd64` |
| Usuário padrão | `root` (ver Segurança) |
| Entry point | `/bin/blackbox_exporter` |
| Porta | `9115/tcp` |
| Código-fonte | `https://github.com/lzocateli/containers/tree/main/blackbox-exporter` |
| Upstream | `https://github.com/prometheus/blackbox_exporter` |

## Início rápido

```bash
docker run -d --name blackbox-exporter -p 9115:9115 --cap-add=NET_RAW \
  -v "$PWD/blackbox:/etc/blackbox_exporter:ro" \
  lzocateli/blackbox-exporter:0.30.0-v1 \
  --config.file=/etc/blackbox_exporter/blackbox.yml
```

## Configuração

### Persistência e mounts

| Caminho no contêiner | Modo | Conteúdo | Backup necessário |
| --- | --- | --- | --- |
| `/etc/blackbox_exporter` | `ro` | `blackbox.yml` | Sim (no Git) |

### Secrets

Nunca grave senhas, tokens ou chaves na imagem ou no Git. Use env files ou arquivos montados somente leitura no host.

## Inicialização e ciclo de vida

Processo único em primeiro plano. Verifique a saúde com `GET http://<host>:9115/-/healthy`.

## Segurança

- Base oficial fixada por digest; atualize o digest a cada nova versão upstream.
- Em Podman rootless, mapeie volumes com `:z` ou `:Z` conforme o compartilhamento.
- Em Podman rootless, o `root` do contêiner é mapeado para o usuário sem privilégio do host.

## Build local

```bash
docker build --pull --tag lzocateli/blackbox-exporter:0.30.0-v1 blackbox-exporter
```

## Tags e compatibilidade

| Tag | Mutabilidade | Uso recomendado |
| --- | --- | --- |
| `0.30.0-v1` | Imutável | Produção no homelab |

Novas versões upstream geram nova tag (`<versao>-v1`); mudanças só deste repositório incrementam o sufixo (`0.30.0-v2`).

## Validação

- `.gitignore` e `.dockerignore` presentes;
- análise do Dockerfile com BuildKit;
- inspeção de vulnerabilidades com `tools/scripts/scan-container-vulnerabilities.ps1 -ContextPath blackbox-exporter`.

## Publicação

Use **Actions > Publicar imagem de container > Run workflow** e informe:

- `context_path`: `blackbox-exporter`;
- `image_name`: `blackbox-exporter`;
- `image_tag`: `0.30.0-v1`;
- `dockerfile`: `Dockerfile`;
- `platforms`: `linux/amd64`.

## Operação

No homelab, o deploy usa os scripts `userapps/utils/runblackbox-exporter.sh` do repositório `lzocateli/monitoring`.

## Limitações conhecidas

- Nenhuma além das da imagem upstream.

## Licenças e fontes

| Componente | Versão | Licença | Fonte |
| --- | --- | --- | --- |
| Conteúdo original deste repositório | Atual | MIT | `https://github.com/lzocateli/containers` |
| blackbox-exporter | 0.30.0 | Apache-2.0 | `https://github.com/prometheus/blackbox_exporter` |

O badge MIT descreve somente o conteúdo original deste repositório. A imagem inclui componentes de terceiros que permanecem sujeitos aos termos e avisos de suas fontes. Consulte a [política de licenciamento](https://github.com/lzocateli/containers/blob/main/LICENSING.md).

## Histórico de alterações

- `0.30.0-v1`: primeira versão neste repositório, com blackbox exporter 0.30.0.
