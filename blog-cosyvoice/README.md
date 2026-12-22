<!--
SPDX-FileCopyrightText: 2024 Lincoln Zocateli
SPDX-License-Identifier: MIT
-->

# CosyVoice

![Docker Hub](https://img.shields.io/badge/image-lzocateli%2Fcosyvoice-2496ED?logo=docker&logoColor=white)
![Version](https://img.shields.io/badge/version-2.3.1--cuda12.1--cudnn8--runtime-2E7D32)
![Base](https://img.shields.io/badge/base-pytorch%2Fpytorch%3A2.3.1--cuda12.1-555555?logo=docker&logoColor=white)
![Platforms](https://img.shields.io/badge/platforms-linux%2Famd64-607D8B)
![Repository code license](https://img.shields.io/badge/repository_code-MIT-1565C0)
![Build](https://img.shields.io/badge/build-validado_na_release-yellow)

Ambiente de síntese de voz com [CosyVoice](https://github.com/FunAudioLLM/CosyVoice)
e Whisper sobre PyTorch com CUDA, usado pelo blog.

## Referência da imagem

| Item | Valor |
| --- | --- |
| Imagem | `lzocateli/cosyvoice:2.3.1-cuda12.1-cudnn8-runtime` |
| Imagem base | `pytorch/pytorch:2.3.1-cuda12.1-cudnn8-runtime` |
| Plataformas | `linux/amd64` (exige GPU NVIDIA para inferência) |
| Usuário padrão | `root` (herdado da base) |
| Diretório de trabalho | `/app` |
| Código-fonte | `https://github.com/lzocateli/containers/tree/main/blog-cosyvoice` |

## Conteúdo e finalidade

- CosyVoice clonado em `/opt/CosyVoice` (com Matcha-TTS em `PYTHONPATH`).
- `openai-whisper` 20231117, ffmpeg e `uv`.
- Não inclui modelos: monte-os em runtime.

## Início rápido

```bash
docker run --rm --gpus all -v "$PWD/models:/app/models" lzocateli/cosyvoice:2.3.1-cuda12.1-cudnn8-runtime python3 -c "import cosyvoice"
podman run --rm --device nvidia.com/gpu=all -v "$PWD/models:/app/models" docker.io/lzocateli/cosyvoice:2.3.1-cuda12.1-cudnn8-runtime python3 -c "import cosyvoice"
```

## Validação

O catálogo marca esta imagem como `validation: check`: o build com CUDA é pesado
e é validado integralmente somente na release. Pull requests executam apenas as
checagens estáticas do diretório e do Dockerfile.

## Licenças e fontes

| Componente | Licença | Fonte |
| --- | --- | --- |
| Conteúdo original deste repositório | MIT | `https://github.com/lzocateli/containers` |
| CosyVoice | Apache-2.0 | `https://github.com/FunAudioLLM/CosyVoice` |
| PyTorch | BSD-3-Clause | `https://github.com/pytorch/pytorch` |
| Whisper | MIT | `https://github.com/openai/whisper` |
| CUDA/cuDNN (base) | Licença NVIDIA | `https://developer.nvidia.com/cuda-toolkit` |

A licença MIT cobre somente o conteúdo original deste repositório. Consulte a
[política de licenciamento](https://github.com/lzocateli/containers/blob/main/LICENSING.md).
