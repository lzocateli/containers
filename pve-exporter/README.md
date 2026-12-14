<!--
SPDX-FileCopyrightText: 2024 Lincoln Zocateli
SPDX-License-Identifier: MIT
-->

# pve-exporter

![Docker Hub](https://img.shields.io/badge/image-lzocateli%2Fpve--exporter-2496ED?logo=docker&logoColor=white)
![Version](https://img.shields.io/badge/version-3.12.0--v1-2E7D32)
![Base](https://img.shields.io/badge/base-prompve%2Fprometheus--pve--exporter%3A3.12.0-555555?logo=docker&logoColor=white)
![Platforms](https://img.shields.io/badge/platforms-linux%2Famd64-607D8B)
![Repository code license](https://img.shields.io/badge/repository_code-MIT-1565C0)
![Build](https://img.shields.io/badge/build-validado-success)

Prometheus PVE exporter 3.12.0 oficial, fixado por digest, com `apk upgrade` e sem o `pip` (sistema e venv), que não é usado em execução e trazia dependências vendorizadas vulneráveis.

## Referência da imagem

| Item | Valor |
| --- | --- |
| Imagem | `lzocateli/pve-exporter:3.12.0-v1` |
| Imagem base | `prompve/prometheus-pve-exporter:3.12.0` (fixada por digest) |
| Plataformas | `linux/amd64` |
| Usuário padrão | `65534:65534` (`nobody`) |
| Entry point | `/opt/prometheus-pve-exporter/bin/pve_exporter` |
| Porta | `9221/tcp` |
| Código-fonte | `https://github.com/lzocateli/containers/tree/main/pve-exporter` |
| Upstream | `https://github.com/prometheus-pve/prometheus-pve-exporter` |

## Início rápido

```bash
docker run -d --name pve-exporter -p 9221:9221 \
  -v "$PWD/pve.yml:/etc/prometheus/pve.yml:ro" \
  lzocateli/pve-exporter:3.12.0-v1
```

## Configuração

### Persistência e mounts

| Caminho no contêiner | Modo | Conteúdo | Backup necessário |
| --- | --- | --- | --- |
| `/etc/prometheus/pve.yml` | `ro` | Credenciais do token da API do Proxmox | Não (secret) |

### Secrets

Nunca grave senhas, tokens ou chaves na imagem ou no Git. Use env files ou arquivos montados somente leitura no host.

## Inicialização e ciclo de vida

Processo único em primeiro plano. Verifique a saúde com `GET http://<host>:9221/metrics`.

## Segurança

- Base oficial fixada por digest; atualize o digest a cada nova versão upstream.
- Em Podman rootless, mapeie volumes com `:z` ou `:Z` conforme o compartilhamento.
- Use um token de API somente leitura (`PVEAuditor`). O arquivo `pve.yml` deve ser legível por `nobody`.

## Build local

```bash
docker build --pull --tag lzocateli/pve-exporter:3.12.0-v1 pve-exporter
```

## Tags e compatibilidade

| Tag | Mutabilidade | Uso recomendado |
| --- | --- | --- |
| `3.12.0-v1` | Imutável | Produção no homelab |

Novas versões upstream geram nova tag (`<versao>-v1`); mudanças só deste repositório incrementam o sufixo (`3.12.0-v2`).

## Validação

- `.gitignore` e `.dockerignore` presentes;
- análise do Dockerfile com BuildKit;
- inspeção de vulnerabilidades com `tools/scripts/scan-container-vulnerabilities.ps1 -ContextPath pve-exporter`.

## Publicação

Use **Actions > Publicar imagem de container > Run workflow** e informe:

- `context_path`: `pve-exporter`;
- `image_name`: `pve-exporter`;
- `image_tag`: `3.12.0-v1`;
- `dockerfile`: `Dockerfile`;
- `platforms`: `linux/amd64`.

## Operação

No homelab, o deploy usa os scripts `userapps/utils/runpve-exporter.sh` do repositório `lzocateli/monitoring`.

## Limitações conhecidas

- Nenhuma além das da imagem upstream.

## Licenças e fontes

| Componente | Versão | Licença | Fonte |
| --- | --- | --- | --- |
| Conteúdo original deste repositório | Atual | MIT | `https://github.com/lzocateli/containers` |
| pve-exporter | 3.12.0 | Apache-2.0 | `https://github.com/prometheus-pve/prometheus-pve-exporter` |

O badge MIT descreve somente o conteúdo original deste repositório. A imagem inclui componentes de terceiros que permanecem sujeitos aos termos e avisos de suas fontes. Consulte a [política de licenciamento](https://github.com/lzocateli/containers/blob/main/LICENSING.md).

## Histórico de alterações

- `3.12.0-v1`: primeira versão neste repositório, com PVE exporter 3.12.0 (antes: 3.8.3 no repositório `monitoring`).
