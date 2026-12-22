<!--
SPDX-FileCopyrightText: 2024 Lincoln Zocateli
SPDX-License-Identifier: MIT
-->

# rclone OneDrive

![Docker Hub](https://img.shields.io/badge/image-lzocateli%2Frclone--onedrive-2496ED?logo=docker&logoColor=white)
![Version](https://img.shields.io/badge/version-1.76.1--v1-2E7D32)
![Base](https://img.shields.io/badge/base-rclone%2Frclone%3A1.76.1-555555?logo=docker&logoColor=white)
![Platforms](https://img.shields.io/badge/platforms-linux%2Famd64-607D8B)
![Repository code license](https://img.shields.io/badge/repository_code-MIT-1565C0)
![Build](https://img.shields.io/badge/build-validado-success)

rclone com cron para backup agendado de um remote OneDrive. O container valida o
crontab, executa o backup uma vez na partida e mantém o cron ativo.

## Referência da imagem

| Item | Valor |
| --- | --- |
| Imagem | `lzocateli/rclone-onedrive:1.76.1-v1` |
| Imagem base | `rclone/rclone:1.76.1`, fixada por digest |
| Plataformas | `linux/amd64` |
| Usuário padrão | `root` (o cron do Alpine roda como root) |
| Entry point | `/bin/sh /userapps/utils/start.sh` |
| Código-fonte | `https://github.com/lzocateli/containers/tree/main/rclone-onedrive` |
| Documentação | `https://github.com/lzocateli/containers/tree/main/rclone-onedrive` |

## Conteúdo e finalidade

- rclone 1.76.1, cronie, Python 3 com `croniter` em venv.
- `start.sh` valida o crontab, executa `backup.sh` e inicia o cron.
- `cronjobs` agenda o backup às 03:30 e um batimento por minuto no log.
- Não inclui credenciais: o `rclone.conf` é montado em runtime.

## Início rápido

Use o `docker-compose.yml` desta pasta como modelo, ajustando volumes e remotes:

```bash
docker compose -f rclone-onedrive/docker-compose.yml up -d
podman compose -f rclone-onedrive/docker-compose.yml up -d
```

## Configuração

| Variável | Obrigatória | Secreta | Padrão | Descrição |
| --- | --- | --- | --- | --- |
| `RCLONE_DEST` | Sim | Não | N/A | Remote e caminho de destino, igual ao bloco do `rclone.conf` (ex.: `onedrivelzocateli:/`) |
| `LOG_FILE_NAME` | Não | Não | `bkp` | Nome do arquivo de log em `/var/log` |
| `TZ` | Não | Não | `America/Sao_Paulo` | Fuso horário do cron |

| Caminho no contêiner | Modo | Conteúdo |
| --- | --- | --- |
| `/config/rclone` | `rw` | `rclone.conf` com o token do OneDrive (secreto) |
| `/data` | `rw` | Destino local da sincronização |
| `/var/log/<LOG_FILE_NAME>` | `rw` | Log do backup |

## Segurança

- O `rclone.conf` contém o token de acesso: não versione nem inclua na imagem.
- Até a `1.0.0`, a base era a tag mutável `master` (build de desenvolvimento do
  rclone). A partir da `1.76.1-v1`, a base é a versão estável fixada por digest e
  os pacotes do Alpine são atualizados no build.

## Build local

```bash
docker build --platform linux/amd64 -t lzocateli/rclone-onedrive:1.76.1-v1 rclone-onedrive
podman build --platform linux/amd64 -t docker.io/lzocateli/rclone-onedrive:1.76.1-v1 rclone-onedrive
```

## Tags e compatibilidade

| Tag | Mutabilidade | Compatibilidade |
| --- | --- | --- |
| `1.76.1-v1` | Imutável | rclone 1.76.1 estável |
| `1.0.0` | Imutável | Base `rclone/rclone:master`; não recomendada |

## Publicação

Use **Actions > Publicar imagem de container** com `context_path=rclone-onedrive`,
`image_name=rclone-onedrive`, `image_tag=1.76.1-v1`, `dockerfile=Dockerfile` e
`platforms=linux/amd64`.

## Licenças e fontes

| Componente | Licença | Fonte |
| --- | --- | --- |
| Conteúdo original deste repositório | MIT | `https://github.com/lzocateli/containers` |
| rclone | MIT | `https://github.com/rclone/rclone` |
| Alpine Linux e pacotes | Diversas (inclui GPL-2.0-only) | `https://www.alpinelinux.org/` |
| croniter | MIT | `https://github.com/kiorky/croniter` |

A licença MIT cobre somente o conteúdo original deste repositório. Consulte a
[política de licenciamento](https://github.com/lzocateli/containers/blob/main/LICENSING.md).
