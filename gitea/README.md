<!--
SPDX-FileCopyrightText: 2024 Lincoln Zocateli
SPDX-License-Identifier: MIT
-->

# Gitea rootless para o homelab

![Docker Hub](https://img.shields.io/badge/image-lzocateli%2Fgitea-2496ED?logo=docker&logoColor=white)
![Version](https://img.shields.io/badge/version-28.5.0--rootless--v1-2E7D32)
![Base](https://img.shields.io/badge/base-gitea%3A28.5.0--rootless-555555?logo=docker&logoColor=white)
![Platforms](https://img.shields.io/badge/platforms-linux%2Famd64-607D8B)
![Repository code license](https://img.shields.io/badge/repository_code-MIT-1565C0)
[![Build](https://img.shields.io/badge/build-GitHub%20Actions-2088FF)](https://github.com/lzocateli/containers/actions/workflows/validate-images.yml)

Gitea 28.5.0 rootless baseado na imagem oficial, com `apk upgrade` dos pacotes Alpine. Usado na VM `vm-monitor` (VMID 310) como servidor Git e mirror de repositórios GitHub/GitLab.

## Referência da imagem

| Item | Valor |
| --- | --- |
| Imagem | `lzocateli/gitea:28.5.0-rootless-v1` |
| Imagem base | `gitea/gitea:28.5.0-rootless` (fixada por digest) |
| Plataformas | `linux/amd64` |
| Usuário padrão | `1000:1000` |
| Entry point | `/usr/bin/dumb-init -- /usr/local/bin/docker-entrypoint.sh` |
| Diretório de trabalho | `/var/lib/gitea` |
| Código-fonte | `https://github.com/lzocateli/containers/tree/main/gitea` |
| Documentação | `https://github.com/lzocateli/containers/tree/main/gitea` |

## Conteúdo e finalidade

### Incluído

- Gitea 28.5.0 rootless oficial.
- Pacotes Alpine atualizados no build (brotli e openssh).

### Não incluído

- Banco PostgreSQL, `app.ini`, `SECRET_KEY` e `INTERNAL_TOKEN`.
- Gitea Actions runner.

## Início rápido

```bash
docker pull lzocateli/gitea:28.5.0-rootless-v1
docker run --rm --entrypoint gitea lzocateli/gitea:28.5.0-rootless-v1 --version
```

## Configuração

### Variáveis de ambiente

| Variável | Obrigatória | Secreta | Padrão | Descrição |
| --- | --- | --- | --- | --- |
| `GITEA__database__*` | Sim, para PostgreSQL | Senha sim | SQLite | Conexão com o banco `gitea`. |
| `GITEA__security__SECRET_KEY`, `GITEA__security__INTERNAL_TOKEN` | Sim | Sim | nenhum | Mantenha os valores existentes entre versões. |

### Portas

| Porta | Protocolo | Exposição recomendada | Finalidade |
| --- | --- | --- | --- |
| `3000/tcp` | TCP | Rede interna, atrás do nginx | UI, API e Git HTTP. |
| `2222/tcp` | TCP | Rede interna | SSH embutido (rootless). |

### Persistência e mounts

| Caminho no contêiner | Modo | Conteúdo | Backup necessário |
| --- | --- | --- | --- |
| `/var/lib/gitea` | `rw` | Repositórios, LFS e dados | Sim |
| `/etc/gitea` | `rw` | `app.ini` | Sim |

### Secrets

Forneça secrets somente no runtime (env file protegido no host, `--secret` ou variável `*_FILE` quando suportada). A imagem não contém credenciais.

## Inicialização e ciclo de vida

Na inicialização o Gitea migra o schema do banco. Faça `gitea dump` e `pg_dump` antes de trocar de versão; o salto 1.23 → 1.27 é suportado diretamente pelo Gitea. A 28.x (sucessora da 1.27) muda o egress das operações Git de rede para um proxy interno: confira as configurações de proxy e egress no `app.ini` e valide os mirrors logo depois de implantar.

## Segurança

- Executa como `1000:1000`, sem root.
- `CVE-2026-73802` afeta o módulo `gitea.com/gitea/runner` embutido no binário e só se aplica a workflows do Gitea Actions com runner; está ignorado no gate do catálogo porque Actions não é usado aqui. Reavalie ao habilitar Actions.
- Não use a linha 28.x sem revisar o roteamento de operações Git pelo proxy interno e as regras de egress, que afetam os mirrors.

## Build local

```bash
docker build \
  --pull \
  --platform linux/amd64 \
  --tag lzocateli/gitea:28.5.0-rootless-v1 \
  gitea
```

## Tags e compatibilidade

| Tag | Mutabilidade | Compatibilidade | Uso recomendado |
| --- | --- | --- | --- |
| `28.5.0-rootless-v1` | Imutável | Gitea 28.5.0 (nova numeração após a 1.27); migração automática a partir de 1.27 | Produção |
| `1.27.3-rootless-v1` | Imutável | Gitea 1.27.x; migração automática a partir de 1.23 | Produção |

O sufixo `-vN` identifica revisões do wrapper sobre a mesma versão upstream. Atualizações chegam por PR do Dependabot e são publicadas com nova tag.

## Validação

O CI constrói a imagem, executa o Trivy e bloqueia vulnerabilidades CRITICAL com correção disponível, exceto a exceção documentada do runner.

## Publicação

Use **Actions > Publicar imagem de container > Run workflow** com `context_path=gitea`, `image_name=gitea`, `image_tag=28.5.0-rootless-v1`, `dockerfile=Dockerfile` e `platforms=linux/amd64`.

## Operação

Deploy: unidade Quadlet rootless do catálogo `vm_monitor.yml` em `lzocateli/ansible-pves` (`projects/pve/vms-podman`), aplicada pelo `vm-stack.yml` (até 2026-12, `deploy/02-gitea.sh` do `lzocateli/proxmox`, arquivado). Backup: `/userapps/scripts/gitea-dump.sh` e `pg_dump` do banco `gitea`.

## Limitações conhecidas

- Exceção Trivy `CVE-2026-73802` até uma release do Gitea com o runner corrigido.

## Licenças e fontes

| Componente | Versão | Licença | Fonte |
| --- | --- | --- | --- |
| Conteúdo original deste repositório | Atual | MIT | `https://github.com/lzocateli/containers` |
| Gitea | 28.5.0 | MIT | `https://github.com/go-gitea/gitea` |

O badge MIT descreve somente o conteúdo original deste repositório. A imagem inclui componentes de terceiros que permanecem sujeitos aos termos e avisos de suas fontes. Consulte a [política de licenciamento](https://github.com/lzocateli/containers/blob/main/LICENSING.md).

## Histórico de alterações

- `28.5.0-rootless-v1`: atualiza para Gitea 28.5.0. O Gitea trocou a numeração (1.27.3 → 28.0.0) e a v28 traz mudanças incompatíveis: operações Git de rede passam por um proxy interno com novas configurações de egress (afeta pull e push mirrors) e `RUN_RETENTION_DAYS` apaga execuções antigas de Actions. Revise o `app.ini` antes de implantar.
- `1.27.3-rootless-v1`: Dockerfile movido do repositório `lzocateli/proxmox` (antes `1.23-rootless`).
