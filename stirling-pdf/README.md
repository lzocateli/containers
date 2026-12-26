<!--
SPDX-FileCopyrightText: 2024 Lincoln Zocateli
SPDX-License-Identifier: MIT
-->

# Stirling-PDF para o homelab

![Docker Hub](https://img.shields.io/badge/image-lzocateli%2Fstirling--pdf-2496ED?logo=docker&logoColor=white)
![Version](https://img.shields.io/badge/version-3.6.1--v1-2E7D32)
![Base](https://img.shields.io/badge/base-s--pdf%3A3.6.1-555555?logo=docker&logoColor=white)
![Platforms](https://img.shields.io/badge/platforms-linux%2Famd64-607D8B)
![Repository code license](https://img.shields.io/badge/repository_code-MIT-1565C0)
[![Build](https://img.shields.io/badge/build-GitHub%20Actions-2088FF)](https://github.com/lzocateli/containers/actions/workflows/validate-images.yml)

Espelho fixado por digest da imagem oficial do Stirling-PDF usada na VM `vm-nginx` (VMID 210), publicada em `pdfadm.lzoca`.

## Referência da imagem

| Item | Valor |
| --- | --- |
| Imagem | `lzocateli/stirling-pdf:3.6.1-v1` |
| Imagem base | `frooodle/s-pdf:3.6.1` (fixada por digest) |
| Plataformas | `linux/amd64` |
| Usuário padrão | `root` no bootstrap (`/scripts/init.sh`), conforme upstream |
| Entry point | `tini -- /scripts/init.sh` |
| Diretório de trabalho | `/app` |
| Código-fonte | `https://github.com/lzocateli/containers/tree/main/stirling-pdf` |
| Documentação | `https://github.com/lzocateli/containers/tree/main/stirling-pdf` |

## Conteúdo e finalidade

### Incluído

- Stirling-PDF 3.6.1 oficial.
- Labels OCI do repositório.

### Não incluído

- Usuários, `settings.yml` e chave de criptografia (gerados em `/configs`).
- Modelos extras de OCR.

## Início rápido

```bash
docker pull lzocateli/stirling-pdf:3.6.1-v1
docker run --rm -p 127.0.0.1:8080:8080 lzocateli/stirling-pdf:3.6.1-v1
```

## Configuração

### Variáveis de ambiente

| Variável | Obrigatória | Secreta | Padrão | Descrição |
| --- | --- | --- | --- | --- |
| `TZ` | Não | Não | UTC | Fuso horário. |
| `SECURITY_ENABLELOGIN` | Não | Não | `settings.yml` | Sobrescreve `security.enableLogin`. Na 3.x o perfil `security` vem ativo; `DOCKER_ENABLE_SECURITY` não controla mais o login. |

### Portas

| Porta | Protocolo | Exposição recomendada | Finalidade |
| --- | --- | --- | --- |
| `8080/tcp` | TCP | Rede Podman interna, atrás do nginx | UI e API. |

### Persistência e mounts

| Caminho no contêiner | Modo | Conteúdo | Backup necessário |
| --- | --- | --- | --- |
| `/configs` | `rw` | `settings.yml`, banco H2, chaves e backups | Sim |
| `/logs` | `rw` | Logs | Não |
| `/usr/share/tessdata` | `rw` | Idiomas extras de OCR | Não |

### Secrets

Forneça secrets somente no runtime (env file protegido no host, `--secret` ou variável `*_FILE` quando suportada). A imagem não contém credenciais.

## Inicialização e ciclo de vida

Na primeira execução são criados `settings.yml`, o banco H2, `credential-encryption.key` e o usuário `admin`. Health: `GET /api/v1/info/status` retorna `{"status":"UP"}`.

## Segurança

- Faça backup de `/configs/credential-encryption.key`; sem ele, segredos de integrações salvos ficam irrecuperáveis.
- Com login habilitado, troque a senha do `admin` padrão no primeiro acesso.
- Não exponha a porta 8080 diretamente.

## Build local

```bash
docker build \
  --pull \
  --platform linux/amd64 \
  --tag lzocateli/stirling-pdf:3.6.1-v1 \
  stirling-pdf
```

## Tags e compatibilidade

| Tag | Mutabilidade | Compatibilidade | Uso recomendado |
| --- | --- | --- | --- |
| `3.6.1-v1` | Imutável | Stirling-PDF 3.6.x; reutiliza `/configs` da 2.x | Produção |

O sufixo `-vN` identifica revisões do wrapper sobre a mesma versão upstream. Atualizações chegam por PR do Dependabot e são publicadas com nova tag.

## Validação

O CI constrói a imagem, executa o Trivy e bloqueia vulnerabilidades CRITICAL com correção disponível.

## Publicação

Use **Actions > Publicar imagem de container > Run workflow** com `context_path=stirling-pdf`, `image_name=stirling-pdf`, `image_tag=3.6.1-v1`, `dockerfile=Dockerfile` e `platforms=linux/amd64`.

## Operação

Deploy: unidade Quadlet rootless do catálogo `vm_nginx.yml` em `lzocateli/ansible-pves` (`projects/pve/vms-podman`), aplicada pelo `vm-stack.yml` (até 2026-12, `deploy/06-stirling-pdf.sh` do `lzocateli/proxmox`, arquivado). Backup de `/configs` antes de atualizar.

## Limitações conhecidas

- Imagem grande (Java, LibreOffice, Tesseract e Python).
- CVE-2026-59414 (CRITICAL, `spring-boot-security` 4.1.2) vem da imagem oficial e está como exceção temporária do gate Trivy em `tools/container-images.json`. A correção está no Spring Boot 4.1.3, mas nenhuma release do Stirling-PDF a trouxe até a 3.6.3 (2026-12-24). No homelab o app roda sem login e só na LAN, atrás do nginx. Atualize para a primeira release com Spring Boot 4.1.3 ou mais novo e remova a exceção (revisão até 2027-01-31).

## Licenças e fontes

| Componente | Versão | Licença | Fonte |
| --- | --- | --- | --- |
| Conteúdo original deste repositório | Atual | MIT | `https://github.com/lzocateli/containers` |
| Stirling-PDF | 3.6.1 | MIT (núcleo) e licença proprietária para recursos pro | `https://github.com/Stirling-Tools/Stirling-PDF` |

O badge MIT descreve somente o conteúdo original deste repositório. A imagem inclui componentes de terceiros que permanecem sujeitos aos termos e avisos de suas fontes. Consulte a [política de licenciamento](https://github.com/lzocateli/containers/blob/main/LICENSING.md).

## Histórico de alterações

- `3.6.1-v1`: substitui o README antigo e a tag `0.32.0`; a VM usava a retag manual `lzocateli/s-pdf:2.9.2`.
