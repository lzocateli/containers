<!--
SPDX-FileCopyrightText: 2026 Lincoln Zocateli
SPDX-License-Identifier: MIT
-->

# unbound

![Docker Hub](https://img.shields.io/badge/image-lzocateli%2Funbound-2496ED?logo=docker&logoColor=white)
![Version](https://img.shields.io/badge/version-1.26.3--v1-2E7D32)
![Base](https://img.shields.io/badge/base-alpine%3A3.25.1-555555?logo=docker&logoColor=white)
![Platforms](https://img.shields.io/badge/platforms-linux%2Famd64-607D8B)
![Repository code license](https://img.shields.io/badge/repository_code-MIT-1565C0)
![Build](https://img.shields.io/badge/build-validado-success)

Resolvedor DNS recursivo [Unbound](https://nlnetlabs.nl/projects/unbound/) 1.26.3 com validação
DNSSEC, sobre a imagem oficial `alpine:3.25.1` fixada por digest, **sem root**, na porta 5353.
Existe para o MTA (Stalwart): Spamhaus e outras DNSBL recusam consultas que chegam de
resolvedores públicos (8.8.8.8, 1.1.1.1, Quad9), e o resolvedor local consulta os
autoritativos direto. Com TCP habilitado, o Stalwart também pode validar DANE na saída.

## Referência da imagem

| Item | Valor |
| --- | --- |
| Imagem | `lzocateli/unbound:1.26.3-v2` |
| Imagem base | `docker.io/library/alpine:3.25.1` (fixada por digest) |
| Pacotes | `unbound=1.26.3-r0`, `dnssec-root`, `drill` |
| Plataformas | `linux/amd64` |
| Usuário padrão | `10053:10053` (`resolver`) |
| Entry point | `/usr/local/bin/entrypoint.sh` (âncora DNSSEC, `unbound-checkconf` e `unbound -d`) |
| Porta | `5353/udp` e `5353/tcp` |
| Health check | `drill -p 5353 @127.0.0.1 localhost A` (não depende da internet) |
| Código-fonte | `https://github.com/lzocateli/containers/tree/main/unbound` |

## Conteúdo e finalidade

### Incluído

- `unbound.conf` endurecido: só redes privadas consultam (`access-control`), `hide-identity`,
  `hide-version`, `deny-any`, `qname-minimisation`, `harden-*`, `aggressive-nsec`.
- Âncora DNSSEC da raiz mantida pelo próprio Unbound (RFC 5011) em `/var/lib/unbound/root.key`,
  copiada do pacote `dnssec-root` na primeira subida.
- Caches pequenos (~100 MiB no total), `prefetch` e `serve-expired`. Consumo medido em repouso:
  ~10 MiB.
- Logs no stderr (`podman logs`).

### Não incluído

- Encaminhamento (`forward-zone`) para resolvedores públicos: ele anularia o motivo da imagem.
- `remote-control` (desligado).

## Início rápido

```bash
podman network create mail
podman run -d --name unbound --network mail --memory=256m \
  --read-only --tmpfs /var/lib/unbound:rw,uid=10053,gid=10053 \
  lzocateli/unbound:1.26.3-v2
```

No Stalwart, use o resolvedor `Custom` apontando para o IP do container na porta 5353, com
um servidor `udp` e um `tcp` (o TCP é exigido para a validação DNSSEC do DANE):

```json
{"@type":"update","object":"DnsResolver","value":{"@type":"Custom","servers":[
  {"address":"<ip do unbound>","port":5353,"protocol":"udp"},
  {"address":"<ip do unbound>","port":5353,"protocol":"tcp"}]}}
```

O Stalwart pede endereço IP, não nome: fixe o IP do container na rede (`--ip`).

## Configuração

### Persistência e mounts

| Caminho no contêiner | Modo | Conteúdo | Backup necessário |
| --- | --- | --- | --- |
| `/var/lib/unbound` | `rw` | `root.key` (âncora DNSSEC atualizada pelo Unbound) | Não; `tmpfs` serve |
| `/etc/unbound/unbound.conf` | `ro` (opcional) | Substitui a configuração embutida | Sim, se trocada |

### Secrets

Nenhum segredo é necessário.

## Segurança

- Roda como `10053:10053`; a porta 5353 dispensa privilégio.
- Recusa consultas de IPs públicos mesmo se a porta for exposta por engano; ainda assim, não
  publique a porta.
- Compatível com `--read-only`, `--cap-drop=ALL` e `--security-opt=no-new-privileges`.

## Build local

```bash
docker build --pull --tag lzocateli/unbound:1.26.3-v2 unbound
bash unbound/scripts/smoke-test.sh --image lzocateli/unbound:1.26.3-v2
```

## Tags e compatibilidade

| Tag | Mutabilidade | Uso recomendado |
| --- | --- | --- |
| `1.26.3-v2` | Imutável | Produção (`harden-referral-path: no`) |
| `1.26.3-v1` | Imutável | Não usar: `harden-referral-path: yes` dava SERVFAIL em domínios na Cloudflare |

Novas versões do pacote geram nova tag (`<versao>-v1`); mudanças só deste repositório
incrementam o sufixo (`1.26.3-v2`).

## Validação

- `.gitignore` e `.dockerignore` presentes, bloqueando `.env` e `.git`;
- análise do Dockerfile com BuildKit, build e Trivy (CRITICAL corrigível bloqueia);
- smoke test `scripts/smoke-test.sh`: UID 10053, `unbound-checkconf`, resposta em UDP e TCP na
  5353 e versão oculta, sem rede.
