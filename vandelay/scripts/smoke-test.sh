#!/usr/bin/env bash
set -Eeuo pipefail

readonly default_image='docker.io/lzocateli/vandelay:2.0.4-v1'
image="$default_image"

show_help() {
  cat <<'HELP'
Uso: smoke-test.sh [--image IMAGEM] [--help]

Roda o vandelay sem rede e confere:
  - o processo roda como 10465 (sem root);
  - a versão é a 2.0.4;
  - "vandelay migrate init" cria um projeto num diretório montado em /data, prova de que o
    binário, o SQLite embutido e a escrita no volume funcionam.
Cada execução usa --rm; o diretório temporário é apagado no fim.

Dependências: Bash 4+ e Docker Engine ou Podman 4+.
CONTAINER_RUNTIME=docker|podman força o runtime; sem ela, usa o que tem a imagem local.

Opções:
  --image IMAGEM   Imagem local a testar (padrão: lzocateli/vandelay:2.0.4-v1)
  -h, --help       Exibe esta ajuda sem acessar o runtime

Exemplo:
  bash vandelay/scripts/smoke-test.sh --image localhost/vandelay:teste

Documentação: vandelay/README.md
HELP
}

fail() {
  printf 'ERRO: %s\n' "$1" >&2
  exit 1
}

while (($#)); do
  case "$1" in
    --image)
      if (($# < 2)); then fail 'Informe uma imagem para --image.'; fi
      image="$2"
      shift 2
      ;;
    -h|--help)
      show_help
      exit 0
      ;;
    *)
      fail "Opção desconhecida: $1. Use --help."
      ;;
  esac
done

# Runtime: CONTAINER_RUNTIME=docker|podman força um deles; sem a variável, usa o
# runtime em que a imagem local existe (docker.exe, docker e podman, nessa ordem).
select_engine() {
  local candidate
  case "${CONTAINER_RUNTIME:-}" in
    docker|podman)
      command -v "$CONTAINER_RUNTIME" >/dev/null 2>&1 || fail "$CONTAINER_RUNTIME não foi encontrado no PATH"
      ENGINE="$CONTAINER_RUNTIME"
      return 0
      ;;
    "") ;;
    *) fail "CONTAINER_RUNTIME inválido: $CONTAINER_RUNTIME (use docker ou podman)" ;;
  esac
  for candidate in docker.exe docker podman; do
    if command -v "$candidate" >/dev/null 2>&1 && "$candidate" image inspect "$image" >/dev/null 2>&1; then
      ENGINE="$candidate"
      return 0
    fi
  done
  fail "imagem local não encontrada no Docker nem no Podman: $image"
}
select_engine

work="$(mktemp -d)"
cleanup() {
  # Arquivos criados pelo UID do container: no Podman rootless, só o namespace apaga.
  if [[ "$ENGINE" == podman ]]; then podman unshare rm -rf -- "$work" 2>/dev/null || true; fi
  rm -rf -- "$work" 2>/dev/null || true
}
trap cleanup EXIT
chmod 0777 "$work"

run() { "$ENGINE" run --rm --network none "$@"; }

uid="$(run --entrypoint id "$image" -u)"
[[ "$uid" == 10465 ]] || fail "o processo deveria rodar como 10465, roda como ${uid}"

version="$(run "$image" --version)"
[[ "$version" == *'2.0.4'* ]] || fail "versão inesperada: ${version}"

run -v "$work:/data:z" "$image" migrate init --scope server >/dev/null 2>&1 \
  || run -v "$work:/data:z" "$image" migrate init --scope server >&2 \
  || fail 'vandelay migrate init falhou.'
[[ -f "$work/plan.toml" ]] || fail 'migrate init não criou o plan.toml em /data.'

printf 'Smoke test aprovado: vandelay %s sem root, projeto criado em /data.\n' "${version##* }"
