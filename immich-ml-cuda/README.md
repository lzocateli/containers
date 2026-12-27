<!--
SPDX-FileCopyrightText: 2026 Lincoln Zocateli
SPDX-License-Identifier: MIT
-->

# Immich Machine Learning (CUDA)

Variante CUDA do serviço de machine learning Immich v3.2.4, usada pela `vm-immich` (VM 610 no pve06, com a NVIDIA RTX 3070 em passthrough). Mesmo tratamento da variante CPU (`immich-ml`): `perl-base` atualizado e AnyIO 4.2.0 trocado por 4.14.2 no virtualenv. Preserva usuário, entrypoint, comando e health check upstream.

## Referência da imagem

| Item | Valor |
| --- | --- |
| Imagem prevista | `lzocateli/immich-ml-cuda:v3.2.4-v1` |
| Base | `ghcr.io/immich-app/immich-machine-learning:v3.2.4-cuda@sha256:b9fdebfe7f07ff71f77e9d67d509d83c5e055da486a07c12080669c82a80c65e` (Ubuntu 22.04, CUDA 12.2, `onnxruntime-gpu` 1.26.0) |
| Plataformas declaradas | `linux/amd64` |
| Usuário, entrypoint e comando | `USER 10001:10001` (`immich`, sem root); `tini --` e `python -m immich_ml` herdados da base |
| Exposição | Rede interna dos containers, sem porta publicada no host |
| Requisitos do host | Driver NVIDIA >= 535 (CUDA 12.2) e o dispositivo entregue ao container (CDI `nvidia.com/gpu=all` no Podman ou `deploy.resources.reservations.devices` no Compose) |
| Código-fonte e documentação | [Repositório da imagem](https://github.com/lzocateli/containers/tree/main/immich-ml-cuda) |

## Conteúdo e finalidade

Inclui a imagem oficial de inferência CUDA (providers `TensorrtExecutionProvider`, `CUDAExecutionProvider` e `CPUExecutionProvider` do ONNX Runtime) com AnyIO 4.14.2, certifi 2026.10.18 (CVE-2026-144304), Pillow 13.0.0 (5 CVEs críticas da 12.3.0) e `perl-base` atualizado. O build prepara esses pacotes num estágio temporário com a mesma base, só com wheels; a imagem final não ganha `pip` novo. O `orjson` tem uma CVE crítica ainda sem correção (CVE-2026-120506), que o gate ignora (`ignore-unfixed`); reavalie quando sair a versão corrigida. Não inclui driver NVIDIA (vem do host pelo CDI), modelos pré-baixados, dados de mídia, servidor, banco nem cache.

## Início rápido

```bash
docker buildx build --pull --platform linux/amd64 --load -t lzocateli/immich-ml-cuda:v3.2.4-v1 immich-ml-cuda
```

Execute com o servidor do mesmo release (`lzocateli/immich-server:v3.2.4-v1`), não isoladamente como serviço público.

## Podman (Quadlet) com CDI

```ini
[Container]
Image=docker.io/lzocateli/immich-ml-cuda:v3.2.4-v1
AddDevice=nvidia.com/gpu=all
Volume=/userapps/var/immich/model-cache:/cache:Z,U
```

O host precisa do `nvidia-container-toolkit` e do `/etc/cdi/nvidia.yaml` gerado por `nvidia-ctk cdi generate`. Confira com `podman run --rm --device nvidia.com/gpu=all <imagem> nvidia-smi` (o `nvidia-smi` vem do host pelo CDI).

## Configuração

| Variável | Obrigatória | Secreta | Origem e função |
| --- | --- | --- | --- |
| `TZ` | Não | Não | Fuso horário. |
| `MACHINE_LEARNING_*` | Não | Não | Ajustes de modelos, workers e tempo ocioso; consulte a documentação da mesma release. |

O volume `/cache` guarda os modelos baixados e o `HF_HOME`; preservá-lo evita novo download. Ele precisa pertencer ao uid 10001. No Podman rootless, `:U` ajusta o dono (no host ele fica com o subuid correspondente; para apagar, use `podman unshare rm -rf <dir>`). No Docker, rode `chown -R 10001:10001 <dir>` uma vez. Um cache criado antes pela imagem que rodava como root precisa dessa troca de dono.

## Inicialização e ciclo de vida

O serviço baixa modelos na primeira utilização; o health check herdado da base não comprova que todos os modelos terminaram de carregar. Reinícios e encerramento seguem o entrypoint upstream. Mantenha o cache enquanto atualiza a stack e avalie a compatibilidade dos modelos após o upgrade.

## Segurança

Não publique a porta interna do serviço, não inclua modelos privados ou credenciais no build e mantenha ACLs do cache limitadas à stack. Não force usuário ou filesystem read-only sem confirmar os diretórios graváveis da imagem upstream.

## Build local

```bash
docker buildx build --check --file immich-ml-cuda/Dockerfile immich-ml-cuda
docker buildx build --pull --platform linux/amd64 --load -t lzocateli/immich-ml-cuda:v3.2.4-v1 immich-ml-cuda
```

## Tags e compatibilidade

| Tag | Mutabilidade | Uso |
| --- | --- | --- |
| `v3.2.4-v1` | Imutável após publicação | Servidor Immich v3.2.4, variante CUDA com AnyIO e Perl corrigidos. |

Não reutilize `v3.2.4-v1` depois de publicada e não publique `latest`.

## Validação

Build local `linux/amd64` em 2026-12-27: `perl-base` `5.34.0-3ubuntu1.13`, AnyIO 4.14.2 importado no runtime e os providers `TensorrtExecutionProvider`, `CUDAExecutionProvider` e `CPUExecutionProvider` disponíveis. O gate de vulnerabilidades da CI (Trivy) decide a publicação. Teste com GPU na `vm-immich` (RTX 3070, driver 595, Podman rootless com CDI): processo como `uid=10001(immich)`, `CUDAExecutionProvider` ativo, embedding CLIP `ViT-B-32__openai` gerado e 436 MiB usados na GPU. Com a Pillow 13: CLIP visual (512 dimensões) e detecção de rostos `buffalo_l` sobre uma foto JPEG da biblioteca, 954 MiB na GPU, sem erros.

## Publicação

No workflow **Publicar imagem de container**, use `context_path=immich-ml-cuda`, `image_name=immich-ml-cuda`, `image_tag=v3.2.4-v1`, `dockerfile=Dockerfile`, `platforms=linux/amd64`.

## Operação

Monitore uso da GPU (`nvidia-smi`), memória e tamanho do cache. Em rollback, mantenha a tag compatível com o servidor; o cache pode ser reconstruído, mas exige rede e tempo de download.

## Troubleshooting

| Sintoma | Verificação | Correção |
| --- | --- | --- |
| Inferência na CPU | Log `Available ORT providers` sem CUDA; `nvidia-smi` no container | Entregar o dispositivo (CDI) e conferir o driver do host >= 535. |
| `unresolvable CDI devices` | `/etc/cdi/nvidia.yaml` no host | `nvidia-ctk cdi generate --output=/etc/cdi/nvidia.yaml` depois de instalar ou trocar o driver. |
| Modelo não carrega | Logs, espaço e permissões de `/cache` | Corrigir permissão/capacidade e repetir a tarefa. |

## Limitações conhecidas

Só NVIDIA (CUDA 12.2). Não inclui teste funcional automatizado dos modelos na CI, que não tem GPU.

## Licenças e fontes

| Componente | Licença | Fonte |
| --- | --- | --- |
| Conteúdo original deste repositório | MIT | [containers](https://github.com/lzocateli/containers) |
| Immich v3.2.4 | AGPL-3.0 | [Immich](https://github.com/immich-app/immich/tree/v3.2.4) |
| Modelos baixados no runtime | Licenças dos modelos individuais | [Documentação de ML](https://docs.immich.app/features/ml-hardware-acceleration/) |

MIT cobre somente o conteúdo original deste repositório. Preserve avisos de terceiros e consulte a [política de licenciamento](https://github.com/lzocateli/containers/blob/main/LICENSING.md) e os avisos distribuídos na imagem.

## Histórico de alterações

- `v3.2.4-v1`: variante CUDA inicial para a `vm-immich`, com AnyIO 4.14.2 e `perl-base` atualizado.
