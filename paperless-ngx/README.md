<!--
SPDX-FileCopyrightText: 2024 Lincoln Zocateli
SPDX-License-Identifier: MIT
-->

# Paperless-ngx para o homelab

![Docker Hub](https://img.shields.io/badge/image-lzocateli%2Fpaperless--ngx-2496ED?logo=docker&logoColor=white)
![Version](https://img.shields.io/badge/version-3.6.0--v1-2E7D32)
![Base](https://img.shields.io/badge/base-paperless--ngx%3A3.6.0-555555?logo=docker&logoColor=white)
![Platforms](https://img.shields.io/badge/platforms-linux%2Famd64-607D8B)
![Repository code license](https://img.shields.io/badge/repository_code-MIT-1565C0)
[![Build](https://img.shields.io/badge/build-GitHub%20Actions-2088FF)](https://github.com/lzocateli/containers/actions/workflows/validate-images.yml)

Paperless-ngx 3.6.0 baseado na imagem oficial, com `apt-get upgrade` dos pacotes Debian e Django 5.2.20 para remover vulnerabilidades CRITICAL corrigíveis. Usado na VM `vm-nginx` (VMID 210).

## Referência da imagem

| Item | Valor |
| --- | --- |
| Imagem | `lzocateli/paperless-ngx:3.6.0-v1` |
| Imagem base | `ghcr.io/paperless-ngx/paperless-ngx:3.6.0` (fixada por digest) |
| Plataformas | `linux/amd64` |
| Usuário padrão | `root` no bootstrap (s6-overlay); a aplicação roda como `USERMAP_UID:USERMAP_GID` |
| Entry point | `/init` |
| Diretório de trabalho | `/usr/src/paperless/src` |
| Código-fonte | `https://github.com/lzocateli/containers/tree/main/paperless-ngx` |
| Documentação | `https://github.com/lzocateli/containers/tree/main/paperless-ngx` |

## Conteúdo e finalidade

### Incluído

- Paperless-ngx 3.6.0 oficial.
- Pacotes Debian 13 atualizados no build.
- Django 5.2.20 (correção de segurança da linha 5.2).

### Não incluído

- PostgreSQL, Redis, Tika e Gotenberg.
- Dados, mídia e chave secreta.

## Início rápido

```bash
docker pull lzocateli/paperless-ngx:3.6.0-v1
docker run --rm --entrypoint python3 lzocateli/paperless-ngx:3.6.0-v1 -c 'import django; print(django.__version__)'
```

## Configuração

### Variáveis de ambiente

| Variável | Obrigatória | Secreta | Padrão | Descrição |
| --- | --- | --- | --- | --- |
| `PAPERLESS_REDIS` | Sim | Pode conter senha | nenhum | URL do Redis. |
| `PAPERLESS_DBENGINE`, `PAPERLESS_DBHOST`, `PAPERLESS_DBNAME`, `PAPERLESS_DBUSER`, `PAPERLESS_DBPASS` | Sim | Senha sim | SQLite | Conexão PostgreSQL. |
| `PAPERLESS_SECRET_KEY` | Sim | Sim | nenhum | Chave do Django; mantenha a mesma entre versões. |
| `PAPERLESS_URL` | Recomendado | Não | nenhum | URL pública atrás do proxy. |
| `USERMAP_UID`, `USERMAP_GID` | Não | Não | `1000` | Identidade da aplicação nos volumes. |

### Portas

| Porta | Protocolo | Exposição recomendada | Finalidade |
| --- | --- | --- | --- |
| `8000/tcp` | TCP | Rede Podman interna, atrás do nginx | UI e API. |

### Persistência e mounts

| Caminho no contêiner | Modo | Conteúdo | Backup necessário |
| --- | --- | --- | --- |
| `/usr/src/paperless/data` | `rw` | Índice e dados da aplicação | Sim |
| `/usr/src/paperless/media` | `rw` | Documentos originais e arquivados | Sim |
| `/usr/src/paperless/consume` | `rw` | Entrada de documentos | Não |
| `/usr/src/paperless/export` | `rw` | Exportações | Sim |

### Secrets

Forneça secrets somente no runtime (env file protegido no host, `--secret` ou variável `*_FILE` quando suportada). A imagem não contém credenciais.

## Inicialização e ciclo de vida

O s6-overlay aplica migrations e inicia webserver, worker e scheduler. **Upgrade a partir da 2.x:** o guia oficial da v3 exige passar antes pela 2.20.15, deixar as migrations concluírem e só então subir a 3.x. O índice de busca é reconstruído na 3.x.

## Segurança

- O bootstrap roda como root para ajustar permissões e depois reduz privilégios.
- Não exponha a porta 8000 diretamente.
- A camada de correção roda `apt-get upgrade` e fixa o Django corrigido; o restante segue o upstream.

## Build local

```bash
docker build \
  --pull \
  --platform linux/amd64 \
  --tag lzocateli/paperless-ngx:3.6.0-v1 \
  paperless-ngx
```

## Tags e compatibilidade

| Tag | Mutabilidade | Compatibilidade | Uso recomendado |
| --- | --- | --- | --- |
| `3.6.0-v1` | Imutável | Paperless-ngx 3.6.x; exige origem 2.20.15 ou 3.x | Produção |

O sufixo `-vN` identifica revisões do wrapper sobre a mesma versão upstream. Atualizações chegam por PR do Dependabot e são publicadas com nova tag.

## Validação

O CI constrói a imagem, executa o Trivy e bloqueia vulnerabilidades CRITICAL com correção disponível.

## Publicação

Use **Actions > Publicar imagem de container > Run workflow** com `context_path=paperless-ngx`, `image_name=paperless-ngx`, `image_tag=3.6.0-v1`, `dockerfile=Dockerfile` e `platforms=linux/amd64`.

## Operação

Deploy: unidade Quadlet rootless do catálogo `vm_nginx.yml` em `lzocateli/ansible-pves` (`projects/pve/vms-podman`), aplicada pelo `vm-stack.yml` (até 2026-12, `deploy/05-paperless.sh` do `lzocateli/proxmox`, arquivado). Faça `pg_dump` do banco `paperless` e backup de `media` antes de atualizar. Rollback exige restaurar o dump.

## Limitações conhecidas

- Permanecem vulnerabilidades sem correção publicada pelo Debian.
- O pin do Django deve ser revisado a cada atualização do upstream.

## Licenças e fontes

| Componente | Versão | Licença | Fonte |
| --- | --- | --- | --- |
| Conteúdo original deste repositório | Atual | MIT | `https://github.com/lzocateli/containers` |
| Paperless-ngx | 3.6.0 | GPL-3.0 | `https://github.com/paperless-ngx/paperless-ngx` |

O badge MIT descreve somente o conteúdo original deste repositório. A imagem inclui componentes de terceiros que permanecem sujeitos aos termos e avisos de suas fontes. Consulte a [política de licenciamento](https://github.com/lzocateli/containers/blob/main/LICENSING.md).

## Histórico de alterações

- `3.6.0-v1`: primeira versão gerenciada neste repositório (antes era retag manual da 2.20.13).
