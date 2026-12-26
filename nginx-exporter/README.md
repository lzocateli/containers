<!--
SPDX-FileCopyrightText: 2024 Lincoln Zocateli
SPDX-License-Identifier: MIT
-->

# nginx-exporter

![Docker Hub](https://img.shields.io/badge/image-lzocateli%2Fnginx--exporter-2496ED?logo=docker&logoColor=white)
![Version](https://img.shields.io/badge/version-1.5.4--v2-2E7D32)
![Base](https://img.shields.io/badge/base-nginx%2Fnginx--prometheus--exporter%3A1.5.4-555555?logo=docker&logoColor=white)
![Platforms](https://img.shields.io/badge/platforms-linux%2Famd64-607D8B)
![Repository code license](https://img.shields.io/badge/repository_code-MIT-1565C0)
![Build](https://img.shields.io/badge/build-validado-success)

NGINX Prometheus exporter 1.5.4 oficial (binário fixado por digest) sobre a base `quay.io/prometheus/busybox`, que traz `/bin/wget` para o healthcheck. A imagem oficial é distroless e não permite healthcheck dentro do container.

## Referência da imagem

| Item | Valor |
| --- | --- |
| Imagem | `lzocateli/nginx-exporter:1.5.4-v2` |
| Imagem base | `quay.io/prometheus/busybox` (fixada por digest); binário de `nginx/nginx-prometheus-exporter:1.5.4` (fixado por digest) |
| Healthcheck sugerido | `/bin/wget -q -O /dev/null -T 10 http://127.0.0.1:9113/metrics` |
| Plataformas | `linux/amd64` |
| Usuário padrão | `1001:1001` |
| Entry point | `/usr/bin/nginx-prometheus-exporter` |
| Porta | `9113/tcp` |
| Código-fonte | `https://github.com/lzocateli/containers/tree/main/nginx-exporter` |
| Upstream | `https://github.com/nginx/nginx-prometheus-exporter` |

## Início rápido

```bash
docker run -d --name nginx-exporter -p 9113:9113 \
  lzocateli/nginx-exporter:1.5.4-v2 \
  --nginx.scrape-uri=http://nginx:8080/stub_status
```

## Configuração

### Persistência e mounts

A imagem não persiste dados.

### Secrets

Nunca grave senhas, tokens ou chaves na imagem ou no Git. Use env files ou arquivos montados somente leitura no host.

## Inicialização e ciclo de vida

Processo único em primeiro plano. Verifique a saúde com `GET http://<host>:9113/metrics`.

## Segurança

- Base oficial fixada por digest; atualize o digest a cada nova versão upstream.
- Em Podman rootless, mapeie volumes com `:z` ou `:Z` conforme o compartilhamento.
- O NGINX precisa expor `stub_status` numa porta interna, acessível pela rede do exporter.

## Build local

```bash
docker build --pull --tag lzocateli/nginx-exporter:1.5.4-v2 nginx-exporter
```

## Tags e compatibilidade

| Tag | Mutabilidade | Uso recomendado |
| --- | --- | --- |
| `1.5.4-v2` | Imutável | Produção no homelab (com wget para healthcheck) |
| `1.5.4-v1` | Imutável | Distroless, sem healthcheck possível |

Novas versões upstream geram nova tag (`<versao>-v1`); mudanças só deste repositório incrementam o sufixo (`1.5.4-v2`).

## Validação

- `.gitignore` e `.dockerignore` presentes;
- análise do Dockerfile com BuildKit;
- inspeção de vulnerabilidades com `tools/scripts/scan-container-vulnerabilities.ps1 -ContextPath nginx-exporter`.

## Publicação

Use **Actions > Publicar imagem de container > Run workflow** e informe:

- `context_path`: `nginx-exporter`;
- `image_name`: `nginx-exporter`;
- `image_tag`: `1.5.4-v2`;
- `dockerfile`: `Dockerfile`;
- `platforms`: `linux/amd64`.

## Operação

Na vm-nginx, o container é uma unidade Quadlet do [ansible-pves `vms-podman`](https://github.com/lzocateli/ansible-pves/tree/main/projects/pve/vms-podman). O script `userapps/utils/runnginx-exporter.sh` do repositório `lzocateli/monitoring` continua valendo para hosts fora do Ansible.

## Limitações conhecidas

- Nenhuma além das da imagem upstream.

## Licenças e fontes

| Componente | Versão | Licença | Fonte |
| --- | --- | --- | --- |
| Conteúdo original deste repositório | Atual | MIT | `https://github.com/lzocateli/containers` |
| nginx-exporter | 1.5.4 | Apache-2.0 | `https://github.com/nginx/nginx-prometheus-exporter` |

O badge MIT descreve somente o conteúdo original deste repositório. A imagem inclui componentes de terceiros que permanecem sujeitos aos termos e avisos de suas fontes. Consulte a [política de licenciamento](https://github.com/lzocateli/containers/blob/main/LICENSING.md).

## Histórico de alterações

- `1.5.4-v1`: primeira versão neste repositório, com NGINX exporter 1.5.4.
