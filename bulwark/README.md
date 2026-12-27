<!--
SPDX-FileCopyrightText: 2026 Lincoln Zocateli
SPDX-License-Identifier: MIT
-->

# bulwark

![Docker Hub](https://img.shields.io/badge/image-lzocateli%2Fbulwark-2496ED?logo=docker&logoColor=white)
![Version](https://img.shields.io/badge/version-1.26.1--v1-2E7D32)
![Base](https://img.shields.io/badge/base-bulwarkmail%2Fwebmail%3A1.26.1-555555?logo=docker&logoColor=white)
![Platforms](https://img.shields.io/badge/platforms-linux%2Famd64-607D8B)
![Repository code license](https://img.shields.io/badge/repository_code-MIT-1565C0)
![Build](https://img.shields.io/badge/build-validado-success)

[Bulwark Webmail](https://bulwarkmail.org) 1.26.1, webmail JMAP feito para o Stalwart: e-mail
(threads, busca, filtros Sieve, S/MIME, envio agendado), calendário (convites iMIP e
assinaturas CalDAV), contatos e arquivos numa só tela, com 2FA e PWA. Imagem oficial (edição
completa, Node.js) fixada por digest, sem root, sem banco de dados.

## Referência da imagem

| Item | Valor |
| --- | --- |
| Imagem | `lzocateli/bulwark:1.26.1-v1` |
| Imagem base | `ghcr.io/bulwarkmail/webmail:1.26.1` (Alpine 3.25, Node 26, fixada por digest) |
| Plataformas | `linux/amd64` |
| Usuário padrão | `1001:65533` (`nextjs`) |
| Entry point | `docker-entrypoint.sh` |
| Comando padrão | `node server.js` |
| Porta | `3000/tcp` |
| Health check | `node /app/healthcheck.mjs` (`GET /api/health/live`) |
| Código-fonte | `https://github.com/lzocateli/containers/tree/main/bulwark` |
| Upstream | `https://github.com/bulwarkmail/webmail` (AGPL-3.0) |

## Conteúdo e finalidade

### Incluído

- A aplicação oficial, sem alterações, com os pacotes do Alpine atualizados no build.
- `BULWARK_TELEMETRY=off` por padrão.
- `HEALTHCHECK` de liveness (não depende do servidor JMAP).

### Não incluído

- Configuração do servidor JMAP e senhas: vêm por variável de ambiente ou pelo assistente.
- A edição "Lite" (arquivos estáticos servidos pelo próprio Stalwart como *Application*): o
  Stalwart baixa esse pacote sem conferir checksum nem assinatura, então não é usada aqui.

## Início rápido

```bash
mkdir -p ./bulwark-data
podman run -d --name bulwark \
  --volume ./bulwark-data:/app/data:U \
  --env JMAP_SERVER_URL=https://mail.example.com \
  --env-file ./bulwark.env \
  lzocateli/bulwark:1.26.1-v1
```

`bulwark.env` (fora do Git) guarda `SESSION_SECRET` (32+ caracteres, `openssl rand -hex 32`)
e `ADMIN_PASSWORD`. Publique a porta 3000 só para o proxy reverso local.

O navegador fala JMAP **direto** com o servidor de e-mail. No Stalwart, ative o CORS
permissivo (`Http.usePermissiveCors`) e exponha `/jmap`, `/.well-known/jmap` e `/dav` em HTTPS
pelo mesmo proxy.

## Configuração

### Variáveis de ambiente

| Variável | Uso |
| --- | --- |
| `JMAP_SERVER_URL` | URL HTTPS do servidor JMAP; pula o assistente inicial |
| `SESSION_SECRET` | Assina as sessões (segredo; 32+ caracteres) |
| `ADMIN_PASSWORD` | Senha do console `/admin` do webmail (segredo) |
| `ADMIN_CONFIG_READONLY` | `true` recusa mudanças de configuração depois do setup |
| `SETTINGS_SYNC_ENABLED` | `true` liga a sincronização cifrada das preferências por conta |
| `BULWARK_TELEMETRY` | `off` (padrão desta imagem) |

### Persistência e mounts

| Caminho no contêiner | Modo | Conteúdo | Backup necessário |
| --- | --- | --- | --- |
| `/app/data` | `rw` | `admin`, `admin-state`, `settings`, `plugin-secrets`, `license` e outros | Sim (perder `plugin-secrets` obriga a reconectar contas externas) |

O diretório montado precisa ser gravável pelo UID 1001 do container (no Podman rootless,
`:U` ou `podman unshare chown 1001:65533`).

### Proxy reverso

Encaminhe `Host`, `X-Forwarded-For` e `X-Forwarded-Proto`. Consumo medido em repouso: ~115 MiB;
use limite de 512 MiB.

### Secrets

Nunca grave `SESSION_SECRET` nem `ADMIN_PASSWORD` na imagem ou no Git; use env file `0600`.

## Segurança

- Roda como `1001:65533`; nada no container exige root.
- Base oficial fixada por digest; a partir da 1.12.0 o upstream publica atestação de
  procedência assinada da imagem (`gh attestation verify`).
- Compatível com `--cap-drop=ALL` e `--security-opt=no-new-privileges`.

## Build local

```bash
docker build --pull --tag lzocateli/bulwark:1.26.1-v1 bulwark
bash bulwark/scripts/smoke-test.sh --image lzocateli/bulwark:1.26.1-v1
```

## Tags e compatibilidade

| Tag | Mutabilidade | Uso recomendado |
| --- | --- | --- |
| `1.26.1-v1` | Imutável | Produção |

Novas versões upstream geram nova tag (`<versao>-v1`); mudanças só deste repositório
incrementam o sufixo (`1.26.1-v2`).

## Validação

- `.gitignore` e `.dockerignore` presentes, bloqueando `.env` e `.git`;
- análise do Dockerfile com BuildKit, build e Trivy (CRITICAL corrigível bloqueia);
- smoke test `scripts/smoke-test.sh`: UID 1001, `/api/health/live`, `HEALTHCHECK` e telemetria
  desligada.
