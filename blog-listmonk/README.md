<!--
SPDX-FileCopyrightText: 2024 Lincoln Zocateli
SPDX-License-Identifier: MIT
-->

# Listmonk para zocate.li

![Docker Hub](https://img.shields.io/badge/image-lzocateli%2Flistmonk-2496ED?logo=docker&logoColor=white)
![Versão](https://img.shields.io/badge/version-6.2.0--v1-2E7D32)
![Base](https://img.shields.io/badge/base-Alpine%203.24.3-555555)
![Plataforma](https://img.shields.io/badge/platform-linux%2Famd64-607D8B)
![Licença do repositório](https://img.shields.io/badge/repository_code-MIT-1565C0)
[![Build](https://img.shields.io/badge/build-GitHub%20Actions-2088FF)](https://github.com/lzocateli/containers/actions/workflows/validate-images.yml)

Listmonk v6.2.0 para newsletters do blog [zocate.li](https://zocate.li). O backend é
recompilado com Go 1.26.12 e dependências corrigidas; o painel e os demais assets
empacotados são os da mesma versão oficial.

## Contrato da imagem

| Item | Valor |
| --- | --- |
| Tag imutável | `lzocateli/listmonk:6.2.0-v1` |
| Runtime | Alpine Linux 3.24.3, `linux/amd64` |
| Processo | `docker-entrypoint.sh ./listmonk` em `/listmonk` |
| Usuário | `root` por padrão para preservar o bootstrap do entrypoint; `PUID`/`PGID` permitem baixar privilégios antes de executar a aplicação |
| Porta | `9000/tcp`; use proxy reverso com TLS para acesso externo |
| Saúde | `GET /health`; não há `HEALTHCHECK` embutido |
| Banco | PostgreSQL externo; a imagem não contém banco, dados ou credenciais |

## Configuração e execução

O [exemplo Compose](https://github.com/lzocateli/containers/blob/main/blog-listmonk/docker-compose.yml)
pressupõe um serviço `postgres` saudável na mesma rede e um banco `listmonk` já
criado para o usuário `blogadmin`. Forneça `LISTMONK_DB_PASSWORD` ao Compose por um
arquivo `.env` local protegido; o exemplo repassa a senha como `LISTMONK_db__password`.

| Variável | Obrigatória | Secreta | Uso |
| --- | --- | --- | --- |
| `LISTMONK_db__password` | Sim | Sim | Senha do PostgreSQL |
| `LISTMONK_db__host`, `LISTMONK_db__user`, `LISTMONK_db__database` | Se diferente do padrão | Não | Sobrescrevem `postgres`, `blogadmin` e `listmonk` |
| `LISTMONK_db__ssl_mode` | Se necessário | Não | Padrão `disable` para a rede interna; use TLS para um banco remoto |
| `TZ` | Não | Não | Fuso horário; padrão `America/Sao_Paulo` |
| `PUID`, `PGID` | Não | Não | Identidade do processo; ajuste as permissões dos mounts ao usá-los |

Também é possível fornecer a senha com `LISTMONK_db__password_FILE` apontando para
um secret montado. Para sobrescrever o TOML, monte `/listmonk/config.toml` como
somente leitura. Monte `/listmonk/uploads` se usar armazenamento local para mídia e
inclua os uploads no backup. Listas, campanhas, usuários e configurações do painel
ficam no PostgreSQL.

```bash
docker run --rm lzocateli/listmonk:6.2.0-v1 ./listmonk --version
```

Em uma instalação nova, inicialize o banco e acesse `http://localhost:9000` para
criar o administrador no painel. O Compose publica a porta somente no loopback.

```bash
docker compose run --rm listmonk ./listmonk --install --idempotent --yes
docker compose up -d listmonk
```

## Atualização de uma instalação existente

1. Faça backup do PostgreSQL e dos uploads e interrompa somente o Listmonk.
2. Com a nova tag no Compose, execute `docker compose pull listmonk` e
   `docker compose run --rm listmonk ./listmonk --upgrade --yes`.
3. Inicie o serviço e confirme `/health`, o login e as integrações via API.

Não execute `--install` em lugar de `--upgrade`. Para reverter uma migração, restaure
o backup pré-atualização antes de voltar à tag antiga. A tag `v6.0.0` permanece
inalterada.

O TOML incluído não define `admin_username` ou `admin_password`. Se a implantação
monta um TOML externo ou injeta essas variáveis legadas, migre as integrações para
credenciais de API próprias **antes** de removê-las. Publicar a imagem não altera
a configuração de `newsletter.zocate.li`.

## Build, validação e publicação

```bash
docker buildx build --check --file blog-listmonk/Dockerfile blog-listmonk
docker build --pull --platform linux/amd64 -t lzocateli/listmonk:6.2.0-v1 blog-listmonk
```

Além do build, valide `./listmonk --version`, a migração/saúde com PostgreSQL
descartável e o scan Trivy da imagem final com `HIGH,CRITICAL`, sem excluir achados
sem correção. Não publique esta versão se houver achados nessas severidades.

No workflow **Publicar imagem de container**, use `blog-listmonk`, `listmonk`,
`6.2.0-v1`, `Dockerfile` e `linux/amd64`. Verifique o relatório e o SBOM antes da
aprovação de `container-release`; confirme o digest no Docker Hub após o push.

## Fontes e licenças

- [Listmonk v6.2.0 e licença AGPL](https://github.com/knadh/listmonk/tree/v6.2.0).
  O [Dockerfile](https://github.com/lzocateli/containers/blob/main/blog-listmonk/Dockerfile)
  fixa a fonte e as bases por digest. O `go.mod` trava os módulos da recompilação;
  `go.sum.security` complementa o `go.sum` upstream com os checksums dos módulos atualizados.
- [Alpine Linux](https://alpinelinux.org/) e [Go](https://go.dev/) e suas dependências
  mantêm as respectivas licenças upstream. O Go é usado somente no estágio de build.
- A licença MIT cobre apenas o conteúdo original deste repositório; consulte
  [LICENSING.md](https://github.com/lzocateli/containers/blob/main/LICENSING.md).
