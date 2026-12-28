<!--
SPDX-FileCopyrightText: 2026 Lincoln Zocateli
SPDX-License-Identifier: MIT
-->

# clamav

![Docker Hub](https://img.shields.io/badge/image-lzocateli%2Fclamav-2496ED?logo=docker&logoColor=white)
![Version](https://img.shields.io/badge/version-1.5.5--v1-2E7D32)
![Base](https://img.shields.io/badge/base-clamav%2Fclamav%3A1.5.5--debian--unprivileged-555555?logo=docker&logoColor=white)
![Platforms](https://img.shields.io/badge/platforms-linux%2Famd64-607D8B)
![Repository code license](https://img.shields.io/badge/repository_code-MIT-1565C0)
![Build](https://img.shields.io/badge/build-validado-success)

Antivírus [ClamAV](https://www.clamav.net) 1.5.5 da variante oficial **sem root**
(`debian-unprivileged`), fixada por digest, com o `clamav-milter` ligado na porta 7357. É o
scanner do Stalwart no estágio DATA do SMTP (objeto `MtaMilter`).

## Referência da imagem

| Item | Valor |
| --- | --- |
| Imagem | `lzocateli/clamav:1.5.5-v1` |
| Imagem base | `docker.io/clamav/clamav:1.5.5-debian-unprivileged` (Debian 13, fixada por digest) |
| Plataformas | `linux/amd64` |
| Usuário padrão | `1000:1000` (`clamav`) |
| Entry point | `/usr/bin/tini -- /init-unprivileged` |
| Portas | `7357/tcp` (milter), `3310/tcp` (clamd, só para diagnóstico) |
| Health check | `clamdcheck.sh` (`PING` no clamd) |
| Código-fonte | `https://github.com/lzocateli/containers/tree/main/clamav` |
| Upstream | `https://github.com/Cisco-Talos/clamav` (GPL-2.0) |

## Conteúdo e finalidade

### Incluído

- `clamd`, `freshclam` e `clamav-milter` da imagem oficial, num único container supervisionado
  pelo `/init-unprivileged` do upstream.
- `clamav-milter.conf` próprio: `OnInfected Reject` (5xx no SMTP), `OnFail Defer` (4xx se o
  clamd falhar), `AddHeader Replace` e `MaxFileSize 50M`.
- Padrões por variável de ambiente (sobrescrevíveis):

| Variável | Valor | Motivo |
| --- | --- | --- |
| `CLAMAV_NO_MILTERD` | `false` | Liga o milter (o upstream o deixa desligado) |
| `CLAMD_CONF_ConcurrentDatabaseReload` | `no` | A recarga das assinaturas não duplica a memória; durante a recarga o milter responde 4xx e o remetente tenta de novo |
| `CLAMD_CONF_StreamMaxLength`, `CLAMD_CONF_MaxFileSize` | `50M` | Iguais ao `MaxFileSize` do milter |
| `CLAMD_CONF_MaxScanSize` | `100M` | Limite de dados descompactados por mensagem |
| `FRESHCLAM_CONF_Checks` | `12` | freshclam consulta os mirrors 12 vezes por dia |

Qualquer opção do `clamd.conf` ou do `freshclam.conf` pode ser trocada com o prefixo
`CLAMD_CONF_` ou `FRESHCLAM_CONF_` (recurso do `/init-unprivileged` oficial).

### Não incluído

- Assinaturas não oficiais (Sanesecurity, URLhaus etc.).
- Quarentena: o milter rejeita a mensagem; não há cópia guardada.

## Memória (importante numa VPS sem swap)

| Situação | Consumo medido |
| --- | --- |
| clamd com as assinaturas oficiais carregadas (main, daily, bytecode) | ~1,0 GiB (medido em 2026-12-27) |
| Recarga com `ConcurrentDatabaseReload yes` (padrão do upstream) | até o dobro por alguns segundos |
| Recarga com `ConcurrentDatabaseReload no` (padrão desta imagem) | sem pico; o clamd pausa durante a recarga |

Use limite de memória de **2 GiB** (`--memory=2g`) e reserve 1,5 GiB. Sem swap, um limite
menor que o pico faz o kernel matar o clamd (OOM) e o milter passa a responder 4xx até o
container voltar.

## Atualização das assinaturas

- O `freshclam` roda como daemon no mesmo container (`--checks=12`) e avisa o clamd
  (`NotifyClamd`), que recarrega sem reiniciar.
- Na primeira subida, sem cache válido em `/var/lib/clamav`, o init baixa a base inicial
  (~110 MB). Mantenha `/var/lib/clamav` num bind mount para não baixar de novo a cada restart.
- A rede precisa de saída HTTPS para `database.clamav.net` (CDN). O mirror bloqueia IPs que
  consultam demais: não reduza o intervalo.

## Integração com o Stalwart

O Stalwart não tem ClamAV nativo; ele o consulta como milter (documentação oficial,
`/docs/mta/filter/milter/`). Objeto do plano:

```json
{"@type":"upsert","object":"MtaMilter","matchOn":["host"],"value":{"mtamilter-clamav":{
  "host":"10.89.10.31","port":7357,"stages":{"data":true},"enable":{"else":"true"},
  "tempFailOnError":true,"protocolVersion":"v6","useTls":false,
  "connectTimeout":30000,"commandTimeout":30000,"dataTimeout":60000,
  "maxResponseSize":52428800}}}
```

Formato conferido com o Stalwart v1.3.2 e o `stalwart-cli` 2.0.2: `value` é um mapa de id local
para objeto, os tempos são em milissegundos e `host` é um IP (o do container na rede `mail`).

`tempFailOnError` faz o Stalwart responder `451 4.3.5` se o ClamAV estiver fora; nenhuma
mensagem passa sem varredura. Teste com o arquivo EICAR (deve receber 5xx).

## Início rápido

```bash
mkdir -p ./clamav-db
podman run -d --name clamav --memory=2g \
  --volume ./clamav-db:/var/lib/clamav:U \
  lzocateli/clamav:1.5.5-v1
```

Não publique as portas: só o MTA, na mesma rede de containers, fala com o milter.

## Configuração

### Persistência e mounts

| Caminho no contêiner | Modo | Conteúdo | Backup necessário |
| --- | --- | --- | --- |
| `/var/lib/clamav` | `rw` | Assinaturas baixadas pelo freshclam | Não (é baixado de novo) |
| `/var/log/clamav` | `rw` | `clamd.log`, `freshclam.log`, `milter.log` | Não; use `tmpfs` com raiz somente leitura |

### Secrets

Nenhum segredo é necessário.

## Segurança

- Roda como `1000:1000`; nada no container exige root.
- Base oficial fixada por digest e pacotes Debian atualizados no build.
- Compatível com `--read-only`, `--cap-drop=ALL` e `--security-opt=no-new-privileges`, com
  `tmpfs` em `/run/clamav`, `/tmp` e `/var/log/clamav`.

## Build local

```bash
docker build --pull --tag lzocateli/clamav:1.5.5-v1 clamav
bash clamav/scripts/smoke-test.sh --image lzocateli/clamav:1.5.5-v1
```

## Tags e compatibilidade

| Tag | Mutabilidade | Uso recomendado |
| --- | --- | --- |
| `1.5.5-v1` | Imutável | Produção |

Novas versões upstream geram nova tag (`<versao>-v1`); mudanças só deste repositório
incrementam o sufixo (`1.5.5-v2`).

## Validação

- `.gitignore` e `.dockerignore` presentes, bloqueando `.env` e `.git`;
- análise do Dockerfile com BuildKit, build e Trivy (CRITICAL corrigível bloqueia);
- smoke test `scripts/smoke-test.sh`: UID 1000, `PING` do clamd, detecção do EICAR e milter
  escutando na 7357, sem rede.
