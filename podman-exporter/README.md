<!--
SPDX-FileCopyrightText: 2024 Lincoln Zocateli
SPDX-License-Identifier: MIT
-->

# Prometheus Podman exporter para o homelab

![Docker Hub](https://img.shields.io/badge/image-lzocateli%2Fpodman--exporter-2496ED?logo=docker&logoColor=white)
![Version](https://img.shields.io/badge/version-1.21.2--v1-2E7D32)
![Base](https://img.shields.io/badge/base-prometheus%2Fbusybox-555555?logo=docker&logoColor=white)
![Platforms](https://img.shields.io/badge/platforms-linux%2Famd64-607D8B)
![Repository code license](https://img.shields.io/badge/repository_code-MIT-1565C0)
[![Build](https://img.shields.io/badge/build-GitHub%20Actions-2088FF)](https://github.com/lzocateli/containers/actions/workflows/validate-images.yml)

`prometheus-podman-exporter` v1.21.2 recompilado da fonte oficial com Go 1.26.12 e dependências corrigidas (podman/v5 5.8.8, gRPC 1.83.2, x/net 0.62.0). Mantém a CLI da linha 1.x usada pelos scripts das VMs Ubuntu 24.04 com Podman 4.9.

## Referência da imagem

| Item | Valor |
| --- | --- |
| Imagem | `lzocateli/podman-exporter:1.21.2-v3` |
| Imagem base | `quay.io/prometheus/busybox:latest` (fixada por digest) |
| Plataformas | `linux/amd64` |
| Usuário padrão | `nobody` |
| Entry point | `/bin/podman_exporter` |
| Diretório de trabalho | `/` |
| Código-fonte | `https://github.com/lzocateli/containers/tree/main/podman-exporter` |
| Documentação | `https://github.com/lzocateli/containers/tree/main/podman-exporter` |

## Conteúdo e finalidade

### Incluído

- Binário remoto (`--tags remote`) compilado com `CGO_ENABLED=0`.
- `go.mod`/`go.sum` locais com as versões corrigidas.
- Busybox para o health check com `wget`.

### Não incluído

- Socket do Podman e `web.yml` (fornecidos pelo host).

## Início rápido

```bash
docker pull lzocateli/podman-exporter:1.21.2-v3
docker run --rm lzocateli/podman-exporter:1.21.2-v3 --version
```

## Configuração

### Variáveis de ambiente

| Variável | Obrigatória | Secreta | Padrão | Descrição |
| --- | --- | --- | --- | --- |
| `CONTAINER_HOST` | Sim | Não | nenhum | Socket do Podman, por exemplo `unix:///run/user/1000/podman/podman.sock`. |
| `HOME` | Sim, com usuário arbitrário | Não | `/` | Use `/tmp`; o cliente Podman precisa de um `HOME` gravável. |

### Portas

| Porta | Protocolo | Exposição recomendada | Finalidade |
| --- | --- | --- | --- |
| `9882/tcp` | TCP | Rede de gerenciamento, com `web.yml` | Métricas Prometheus. |

### Persistência e mounts

| Caminho no contêiner | Modo | Conteúdo | Backup necessário |
| --- | --- | --- | --- |
| Caminho do socket | `rw` | Socket do Podman rootless | Não |
| `/etc/prometheus` | `ro` | `web.yml` (TLS/basic auth) | Sim |

### Secrets

Forneça secrets somente no runtime (env file protegido no host, `--secret` ou variável `*_FILE` quando suportada). A imagem não contém credenciais.

## Inicialização e ciclo de vida

Processo único sem estado. Health: `/bin/busybox wget -S -O /dev/null http://127.0.0.1:9882/metrics` deve retornar 200 ou 401 (com basic auth).

## Segurança

- Executa como `nobody` ou como o UID informado em `--user`.
- O acesso ao socket equivale a controle do Podman do usuário; restrinja a porta com `web.yml`.
- Restam somente vulnerabilidades HIGH sem correção em `github.com/docker/docker`.

## Build local

```bash
docker build \
  --pull \
  --platform linux/amd64 \
  --tag lzocateli/podman-exporter:1.21.2-v3 \
  podman-exporter
```

## Tags e compatibilidade

| Tag | Mutabilidade | Compatibilidade | Uso recomendado |
| --- | --- | --- | --- |
| `1.21.2-v3` | Imutável | CLI 1.x (`--web.config.file`, `-a`, `-l`), igual à v2; base busybox com digest atual | Produção |
| `1.21.2-v2` | Imutável | CLI 1.x (`--web.config.file`, `-a`, `-l`); a v2 troca underline por hífen nas flags | Produção |

O sufixo `-vN` identifica revisões do wrapper sobre a mesma versão upstream. Atualizações chegam por PR do Dependabot e são publicadas com nova tag.

## Validação

O CI constrói a imagem, executa o Trivy e bloqueia vulnerabilidades CRITICAL com correção disponível. Smoke local: métricas `podman_container_info` coletadas via socket rootless.

## Publicação

Use **Actions > Publicar imagem de container > Run workflow** com `context_path=podman-exporter`, `image_name=podman-exporter`, `image_tag=1.21.2-v3`, `dockerfile=Dockerfile` e `platforms=linux/amd64`.

## Operação

Deploy: unidade Quadlet rootless `vm_podman_exporter`, comum às três VMs, em `lzocateli/ansible-pves` (`projects/pve/vms-podman`), aplicada pelo `vm-stack.yml` (até 2026-12, os `deploy/0N-podman-exporter.sh` do `lzocateli/proxmox`, arquivados). Para atualizar, ajuste o commit e o checksum em `ADD` e regenere `go.mod`/`go.sum`.

## Limitações conhecidas

- A migração para a v2.x fica para quando as VMs tiverem Podman compatível e os scripts forem revisados.

## Licenças e fontes

| Componente | Versão | Licença | Fonte |
| --- | --- | --- | --- |
| Conteúdo original deste repositório | Atual | MIT | `https://github.com/lzocateli/containers` |
| prometheus-podman-exporter | 1.21.2 | Apache-2.0 | `https://github.com/containers/prometheus-podman-exporter` |
| BusyBox | latest (digest fixo) | GPL-2.0 | `https://quay.io/repository/prometheus/busybox` |

O badge MIT descreve somente o conteúdo original deste repositório. A imagem inclui componentes de terceiros que permanecem sujeitos aos termos e avisos de suas fontes. Consulte a [política de licenciamento](https://github.com/lzocateli/containers/blob/main/LICENSING.md).

## Histórico de alterações

- `1.21.2-v3`: atualiza o digest de `quay.io/prometheus/busybox`, porque o anterior foi removido upstream e o build falhava; binário e flags iguais à `v2`.
- `1.21.2-v2`: Dockerfile movido do repositório `monitoring`; recompilação com dependências corrigidas (antes espelho da `v1.21.0`).
