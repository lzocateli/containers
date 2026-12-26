<!--
SPDX-FileCopyrightText: 2024 Lincoln Zocateli
SPDX-License-Identifier: MIT
-->

# n8n para o homelab

![Docker Hub](https://img.shields.io/badge/image-lzocateli%2Fn8n-2496ED?logo=docker&logoColor=white)
![Version](https://img.shields.io/badge/version-3.7.4--v1-2E7D32)
![Base](https://img.shields.io/badge/base-n8nio%2Fn8n%3A3.7.4-555555?logo=docker&logoColor=white)
![Platforms](https://img.shields.io/badge/platforms-linux%2Famd64-607D8B)
![Repository code license](https://img.shields.io/badge/repository_code-MIT-1565C0)
[![Build](https://img.shields.io/badge/build-GitHub%20Actions-2088FF)](https://github.com/lzocateli/containers/actions/workflows/validate-images.yml)

Espelho fixado por digest da imagem oficial do n8n usada na VM `vm-nginx` (VMID 210) para automações do homelab, incluindo a publicação social do blog zocate.li. Não altera o conteúdo upstream; apenas acrescenta labels OCI e garante uma tag imutável no namespace `lzocateli`.

## Referência da imagem

| Item | Valor |
| --- | --- |
| Imagem | `lzocateli/n8n:3.7.4-v1` |
| Imagem base | `n8nio/n8n:3.7.4` (fixada por digest) |
| Plataformas | `linux/amd64` |
| Usuário padrão | `node` (UID 1000) |
| Entry point | `tini -- /docker-entrypoint.sh` |
| Diretório de trabalho | `/home/node` |
| Código-fonte | `https://github.com/lzocateli/containers/tree/main/n8n` |
| Documentação | `https://github.com/lzocateli/containers/tree/main/n8n` |

## Conteúdo e finalidade

### Incluído

- n8n 3.7.4 oficial (linha 3.x).
- Labels OCI do repositório.

### Não incluído

- Banco PostgreSQL, chave de criptografia e credenciais.

## Início rápido

```bash
docker pull lzocateli/n8n:3.7.4-v1
docker run --rm --entrypoint n8n lzocateli/n8n:3.7.4-v1 --version
```

## Configuração

### Variáveis de ambiente

| Variável | Obrigatória | Secreta | Padrão | Descrição |
| --- | --- | --- | --- | --- |
| `N8N_ENCRYPTION_KEY` | Sim | Sim | nenhum | Chave das credenciais salvas; deve ser a mesma das versões anteriores. |
| `DB_TYPE`, `DB_POSTGRESDB_*` | Sim, para PostgreSQL | Senha sim | SQLite | Conexão com o banco `n8n`. |
| `WEBHOOK_URL`, `N8N_HOST`, `N8N_PROTOCOL` | Recomendado | Não | nenhum | URL pública atrás do proxy reverso. |
| `GENERIC_TIMEZONE`, `TZ` | Não | Não | UTC | Fuso dos agendamentos. |

### Portas

| Porta | Protocolo | Exposição recomendada | Finalidade |
| --- | --- | --- | --- |
| `5678/tcp` | TCP | Rede Podman interna, atrás do nginx | UI, API e webhooks. |

### Persistência e mounts

| Caminho no contêiner | Modo | Conteúdo | Backup necessário |
| --- | --- | --- | --- |
| `/home/node/.n8n` | `rw` | Configuração, chave e arquivos locais | Sim |

### Secrets

Forneça secrets somente no runtime (env file protegido no host, `--secret` ou variável `*_FILE` quando suportada). A imagem não contém credenciais.

## Inicialização e ciclo de vida

Na inicialização o n8n aplica migrations no banco configurado. Faça `pg_dump` do banco antes de trocar de versão. O endpoint `GET /healthz` responde quando o processo está pronto.

## Segurança

- Executa como `node`, sem root.
- Não exponha a porta 5678 diretamente; publique via proxy reverso com TLS.
- Atualizações seguem PRs do Dependabot e o gate de vulnerabilidades CRITICAL corrigíveis.

## Build local

```bash
docker build \
  --pull \
  --platform linux/amd64 \
  --tag lzocateli/n8n:3.7.4-v1 \
  n8n
```

## Tags e compatibilidade

| Tag | Mutabilidade | Compatibilidade | Uso recomendado |
| --- | --- | --- | --- |
| `3.7.4-v1` | Imutável | n8n 3.7.x; migrations automáticas a partir de 2.x, com relatório de migração da v3 | Produção |
| `2.50.11-v1` | Imutável | n8n 2.50.x; migrations automáticas a partir de 2.x | Produção |

O sufixo `-vN` identifica revisões do wrapper sobre a mesma versão upstream. Atualizações chegam por PR do Dependabot e são publicadas com nova tag.

## Validação

O CI constrói a imagem, executa o Trivy e bloqueia vulnerabilidades CRITICAL com correção disponível.

## Publicação

Use **Actions > Publicar imagem de container > Run workflow** com `context_path=n8n`, `image_name=n8n`, `image_tag=3.7.4-v1`, `dockerfile=Dockerfile` e `platforms=linux/amd64`.

## Operação

Deploy: unidade Quadlet rootless do catálogo `vm_nginx.yml` em `lzocateli/ansible-pves` (`projects/pve/vms-podman`), aplicada pelo `vm-stack.yml` (até 2026-12, `deploy/03-n8n.sh` do `lzocateli/proxmox`, arquivado). Rollback: restaurar o dump do banco e voltar para a tag anterior.

## Limitações conhecidas

- Herda as vulnerabilidades HIGH ainda sem correção na imagem upstream.

## Licenças e fontes

| Componente | Versão | Licença | Fonte |
| --- | --- | --- | --- |
| Conteúdo original deste repositório | Atual | MIT | `https://github.com/lzocateli/containers` |
| n8n | 3.7.4 | Sustainable Use License | `https://github.com/n8n-io/n8n` |

O badge MIT descreve somente o conteúdo original deste repositório. A imagem inclui componentes de terceiros que permanecem sujeitos aos termos e avisos de suas fontes. Consulte a [política de licenciamento](https://github.com/lzocateli/containers/blob/main/LICENSING.md).

## Histórico de alterações

- `3.7.4-v1`: atualiza para n8n 3.7.4 (linha 3.x). A v3 remove nós (ex.: LangChain Code) e gera um relatório de migração que pode indicar execuções que vão falhar; revise os workflows antes de implantar. A CVE CRITICAL do `mongodb` que mantinha a imagem na 2.x não aparece mais no Trivy.
- `2.50.11-v1`: primeira versão gerenciada neste repositório (antes era retag manual de `n8nio/n8n:2.15.0`).
