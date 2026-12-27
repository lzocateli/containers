<!--
SPDX-FileCopyrightText: 2026 Lincoln Zocateli
SPDX-License-Identifier: MIT
-->

# stalwart

![Docker Hub](https://img.shields.io/badge/image-lzocateli%2Fstalwart-2496ED?logo=docker&logoColor=white)
![Version](https://img.shields.io/badge/version-v1.3.2--v1-2E7D32)
![Base](https://img.shields.io/badge/base-stalwartlabs%2Fstalwart%3Av1.3.2-555555?logo=docker&logoColor=white)
![Platforms](https://img.shields.io/badge/platforms-linux%2Famd64-607D8B)
![Repository code license](https://img.shields.io/badge/repository_code-MIT-1565C0)
![Build](https://img.shields.io/badge/build-validado-success)

Servidor de e-mail [Stalwart](https://stalw.art) v1.3.2 (SMTP, IMAP, JMAP, CalDAV, CardDAV,
WebDAV, Exchange/ActiveSync e administração web), da imagem oficial fixada por digest, com o
`stalwart-cli` 2.0.2 embutido para a configuração declarativa (`stalwart-cli apply`). Roda sem
root. É a imagem do e-mail da VPS de produção (`mail.altivy.it`), atrás do nginx.

## Referência da imagem

| Item | Valor |
| --- | --- |
| Imagem | `lzocateli/stalwart:v1.3.2-v1` |
| Imagem base | `docker.io/stalwartlabs/stalwart:v1.3.2` (Debian 13, fixada por digest) |
| CLI | `stalwart-cli` 2.0.2 (`github.com/stalwartlabs/cli`, musl estático, SHA-256 conferido no build) |
| Plataformas | `linux/amd64` |
| Usuário padrão | `2000:2000` (`stalwart`) |
| Entry point | `/usr/local/bin/stalwart` |
| Comando padrão | `--config /etc/stalwart/config.json` |
| Health check | `curl $STALWART_HEALTHCHECK_URL` (padrão `http://127.0.0.1:8080/healthz/live`) |
| Código-fonte | `https://github.com/lzocateli/containers/tree/main/stalwart` |
| Upstream | `https://github.com/stalwartlabs/stalwart` (AGPL-3.0) |

## Conteúdo e finalidade

### Incluído

- Binário oficial do Stalwart v1.3.2, sem alterações.
- Pacotes do Debian atualizados no build (`apt-get upgrade`).
- `stalwart-cli` para aplicar planos NDJSON (`apply`, `apply --dry-run`), consultar objetos e
  descrever o esquema (`describe`).
- `HEALTHCHECK` no HTTP interno.

### Não incluído

- `config.json`, certificados, chaves DKIM e senhas: tudo fica em bind mount ou no data store.
- Antivírus (use `lzocateli/clamav` como milter) e resolvedor DNS (use `lzocateli/unbound`).
- Webmail (use `lzocateli/bulwark`).

## Início rápido

O padrão deste repositório é subir primeiro em modo de recuperação, aplicar o plano e só então
ligar os serviços de e-mail:

```bash
mkdir -p ./etc ./data
printf '%s\n' '{"@type":"RocksDb","path":"/var/lib/stalwart/"}' > ./etc/config.json

# Podman rootless: :U entrega os diretórios ao UID 2000 do namespace.
podman run -d --name stalwart \
  --publish 127.0.0.1:8080:8080 \
  --env STALWART_RECOVERY_MODE=1 \
  --env-file ./recovery.env \
  --volume ./etc:/etc/stalwart:U \
  --volume ./data:/var/lib/stalwart:U \
  lzocateli/stalwart:v1.3.2-v1
```

`recovery.env` contém só `STALWART_RECOVERY_ADMIN=admin:<senha>` e fica fora do Git (o
`.gitignore` bloqueia `.env*`). Depois:

```bash
podman exec -e HOME=/tmp -e STALWART_PASSWORD="$(cat ./admin.pass)" stalwart \
  stalwart-cli --url http://127.0.0.1:8080 --user admin apply --dry-run --file /etc/stalwart/plan.ndjson
```

Remova `STALWART_RECOVERY_MODE` e `STALWART_RECOVERY_ADMIN` e reinicie para subir os
listeners definidos no plano.

## Configuração

### Persistência e mounts

| Caminho no contêiner | Modo | Conteúdo | Backup necessário |
| --- | --- | --- | --- |
| `/etc/stalwart` | `rw` | `config.json` (só o data store) e o plano NDJSON | Sim |
| `/var/lib/stalwart` | `rw` | RocksDB: mensagens, blobs, índice de busca e configuração | Sim, pelo backup embutido (nunca copie arquivos com o servidor no ar) |
| `/backup` (opcional) | `rw` | Destino do backup embutido do Stalwart | É o próprio backup |

O RocksDB só pode ser aberto por um processo e deve ficar em disco local, nunca em NFS.

### Portas

A imagem herda os `EXPOSE` da oficial (25, 465, 587, 993 e outras), mas quem define o que escuta
é o objeto `NetworkListener` do plano. Como o processo não é root, use portas altas dentro do
container (por exemplo `2525`, `4650`, `9930` e `8080`) e deixe as portas públicas para o
proxy de entrada, com PROXY protocol nas portas de e-mail (`proxyTrustedNetworks` ou
`overrideProxyTrustedNetworks` no listener).

### Variáveis de ambiente

| Variável | Uso |
| --- | --- |
| `STALWART_RECOVERY_MODE=1` | Só a API de gestão e a WebUI em HTTP 8080; nenhum serviço de e-mail |
| `STALWART_RECOVERY_ADMIN=admin:<senha>` | Administrador temporário; remova depois da configuração inicial |
| `STALWART_HEALTHCHECK_URL` | URL do teste de saúde (padrão `http://127.0.0.1:8080/healthz/live`) |

### Secrets

Nunca grave senhas, tokens ou chaves na imagem ou no Git. Passe a senha de recuperação por env
file `0600` e o token do Cloudflare (ACME DNS-01 e DKIM) pelo próprio data store, aplicado a
partir de um cofre (no ansible-pves, Ansible Vault).

## Inicialização e ciclo de vida

Processo único em primeiro plano. Sem `config.json`, o servidor entra no assistente de
configuração (bootstrap); por isso o fluxo acima cria o arquivo antes. Mudanças aplicadas pelo
`stalwart-cli` normalmente pedem `stalwart-cli create Action/ReloadSettings` ou um restart.

## Segurança

- Roda como `2000:2000`; nada no container exige root (o SonarCloud reprova `USER` root).
- Base oficial e CLI fixados por digest e SHA-256.
- Não exponha a porta 8080 fora do host: ela atende o assistente e a API sem proteção contra
  tentativa de senha.
- Use `--read-only`, `--cap-drop=ALL` e `--security-opt=no-new-privileges`; o processo só
  grava nos dois volumes.

## Build local

```bash
docker build --pull --tag lzocateli/stalwart:v1.3.2-v1 stalwart
bash stalwart/scripts/smoke-test.sh --image lzocateli/stalwart:v1.3.2-v1
```

## Tags e compatibilidade

| Tag | Mutabilidade | Uso recomendado |
| --- | --- | --- |
| `v1.3.2-v1` | Imutável | Produção |

Novas versões upstream geram nova tag (`<versao>-v1`); mudanças só deste repositório
incrementam o sufixo (`v1.3.2-v2`). Atualizações de versão do Stalwart podem migrar o data
store: faça o backup embutido antes.

## Validação

- `.gitignore` e `.dockerignore` presentes, bloqueando `.env` e `.git`;
- análise do Dockerfile com BuildKit, build e Trivy (CRITICAL corrigível bloqueia);
- smoke test `scripts/smoke-test.sh`: modo de recuperação, UID 2000, `/healthz/live` e
  `stalwart-cli describe`.
