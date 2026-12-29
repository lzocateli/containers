<!--
SPDX-FileCopyrightText: 2026 Lincoln Zocateli
SPDX-License-Identifier: MIT
-->

# vandelay

![Docker Hub](https://img.shields.io/badge/image-lzocateli%2Fvandelay-2496ED?logo=docker&logoColor=white)
![Version](https://img.shields.io/badge/version-2.0.4--v1-2E7D32)
![Base](https://img.shields.io/badge/base-alpine%3A3.25.1-555555?logo=docker&logoColor=white)
![Platforms](https://img.shields.io/badge/platforms-linux%2Famd64-607D8B)
![Repository code license](https://img.shields.io/badge/repository_code-MIT-1565C0)
![Build](https://img.shields.io/badge/build-validado-success)

[Vandelay](https://github.com/stalwartlabs/vandelay) 2.0.4 é a ferramenta oficial do Stalwart para
migrar servidores inteiros ou contas avulsas. Lê Microsoft 365 (Graph), Exchange (EWS), Google
Workspace, qualquer IMAP, Dovecot, Zimbra e outros, e grava no Stalwart 1.2 ou mais novo. A
imagem usa o binário musl estático do release oficial, conferido por SHA-256, sobre Alpine, sem
root e sem portas.

## Referência da imagem

| Item | Valor |
| --- | --- |
| Imagem | `lzocateli/vandelay:2.0.4-v1` |
| Imagem base | `alpine:3.25.1` (fixada por digest) |
| Plataformas | `linux/amd64` |
| Usuário padrão | `10465:10465` (`vandelay`) |
| Diretório de trabalho | `/data` (projeto da migração) |
| Entry point | `vandelay` |
| Comando padrão | `--help` |
| Portas | nenhuma |
| Código-fonte | `https://github.com/lzocateli/containers/tree/main/vandelay` |
| Upstream | `https://github.com/stalwartlabs/vandelay` (AGPL-3.0-only ou licença comercial SEL) |

## Conteúdo e finalidade

O projeto de uma migração é um diretório: `plan.toml`, `state.sqlite` (contas, tarefas e
auditoria), `accounts/` (um arquivo por conta), `logs/`, `reports/` e `secrets.vault`. Ele fica
num bind mount em `/data`, que guarda o estado entre os passes (cópia inicial, passes delta e
passe final no corte do MX). Vandelay só lê a origem: nunca apaga nada no M365.

## Início rápido

```bash
mkdir -p ./migracao && podman unshare chown 10465:10465 ./migracao
alias vandelay='podman run --rm -it -v ./migracao:/data:Z \
  -e VANDELAY_SECRETS_PASSPHRASE -e VANDELAY_TARGET_PASSWORD \
  docker.io/lzocateli/vandelay:2.0.4-v1'

vandelay migrate init --scope server
vandelay migrate target --url https://mail.example.org --auth basic \
  --user admin --password env:VANDELAY_TARGET_PASSWORD
vandelay migrate source --system m365 --tenant "$M365_TENANT" \
  --client-id "$M365_CLIENT_ID" --client-secret ask
vandelay migrate test source && vandelay migrate test target
vandelay migrate discover && vandelay migrate preflight --sample 5
```

No Docker, troque `podman unshare chown` por `chown 10465:10465` ou rode com
`--user "$(id -u):$(id -g)"`.

## Configuração

- Segredos nunca vão no plano: `ask` pede no terminal; em execuções sem terminal, use `env:NOME`
  ou `file:CAMINHO` (relativo ao projeto). Senhas literais são recusadas.
- O cofre do projeto (`secrets.vault`) abre com `--key-file`, depois `VANDELAY_SECRETS_PASSPHRASE`
  e, por último, um prompt.
- Microsoft 365: app registration single-tenant no Entra ID, com permissões de **aplicação** do
  Graph (`User.Read.All`, `Domain.Read.All`, `GroupMember.Read.All`, `Mail.Read`,
  `MailboxSettings.Read`, `Calendars.Read`, `Contacts.Read`, `Files.Read.All`) e consentimento de
  administrador. A credencial é um segredo do cliente ou um certificado PEM.
- Guia embutido: `vandelay migrate guide m365`.

## Segurança

- Sem root (10465) e sem portas. O container só sai para a origem e para o Stalwart.
- O diretório do projeto contém o e-mail das contas copiadas: deixe-o com 0700 e apague-o depois
  da migração.
- Binário do release oficial conferido por SHA-256 no build.

## Build local

```bash
docker build --pull --tag lzocateli/vandelay:2.0.4-v1 vandelay
bash vandelay/scripts/smoke-test.sh --image lzocateli/vandelay:2.0.4-v1
```

## Tags e compatibilidade

| Tag | Vandelay | Base | Observação |
| --- | --- | --- | --- |
| `2.0.4-v1` | 2.0.4 | Alpine 3.25.1 | Primeira versão |
