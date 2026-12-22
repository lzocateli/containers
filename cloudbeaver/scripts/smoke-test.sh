#!/usr/bin/env bash
set -Eeuo pipefail

readonly default_image='docker.io/lzocateli/cloudbeaver:26.1.4-v1'
image="$default_image"
timeout_seconds=300

show_help() {
  cat <<'HELP'
Uso: smoke-test.sh [--image IMAGEM] [--timeout SEGUNDOS] [--help]

Sobe a imagem CloudBeaver com workspace vazio, aguarda a interface web responder
HTTP 200 na porta 8978 e falha se o servidor registrar erro de carga de classes
OSGi (por exemplo, jar substituido dentro de um bundle). O container de teste e
removido ao terminar.

Dependencias: Bash 4+, curl e Docker Engine ou Podman 4+.
CONTAINER_RUNTIME=docker|podman forca o runtime; sem ela, usa o que tem a imagem local.

Opcoes:
  --image IMAGEM       Imagem local a testar (padrao: lzocateli/cloudbeaver:26.1.4-v1)
  --timeout SEGUNDOS   Limite para a interface responder (padrao: 300)
  -h, --help           Exibe esta ajuda sem acessar o runtime

Exemplo:
  bash cloudbeaver/scripts/smoke-test.sh --image lzocateli/cloudbeaver:26.1.4-v1

Documentacao: cloudbeaver/README.md
HELP
}

fail() {
  printf 'ERRO: %s\n' "$1" >&2
  exit 1
}

while (($#)); do
  case "$1" in
    --image)
      (($# >= 2)) || fail 'Informe uma imagem para --image.'
      image="$2"
      shift 2
      ;;
    --timeout)
      (($# >= 2)) || fail 'Informe segundos para --timeout.'
      [[ "$2" =~ ^[1-9][0-9]*$ ]] || fail '--timeout deve ser um inteiro positivo.'
      timeout_seconds="$2"
      shift 2
      ;;
    -h|--help)
      show_help
      exit 0
      ;;
    *)
      fail "Opcao desconhecida: $1. Use --help."
      ;;
  esac
done

# Runtime: CONTAINER_RUNTIME=docker|podman forca um deles; sem a variavel, usa o
# runtime em que a imagem local existe (docker.exe, docker e podman, nessa ordem).
select_engine() {
  local candidate
  case "${CONTAINER_RUNTIME:-}" in
    docker|podman)
      command -v "$CONTAINER_RUNTIME" >/dev/null 2>&1 || fail "$CONTAINER_RUNTIME nao foi encontrado no PATH"
      ENGINE="$CONTAINER_RUNTIME"
      return 0
      ;;
    "") ;;
    *) fail "CONTAINER_RUNTIME invalido: $CONTAINER_RUNTIME (use docker ou podman)" ;;
  esac
  for candidate in docker.exe docker podman; do
    if command -v "$candidate" >/dev/null 2>&1 && "$candidate" image inspect "$image" >/dev/null 2>&1; then
      ENGINE="$candidate"
      return 0
    fi
  done
  fail "imagem local nao encontrada no Docker nem no Podman: $image"
}
select_engine
command -v curl >/dev/null || fail 'curl nao encontrado.'

app="cloudbeaver-smoke-${RANDOM}${RANDOM}"

cleanup() {
  "$ENGINE" rm --force "$app" >/dev/null 2>&1 || true
}
trap cleanup EXIT

"$ENGINE" run --detach --name "$app" --publish 127.0.0.1::8978 "$image" >/dev/null
port="$("$ENGINE" port "$app" 8978/tcp | head -n 1 | sed 's/.*://')"
[[ "$port" =~ ^[0-9]+$ ]] || fail 'Nao foi possivel descobrir a porta publicada.'

start=$SECONDS
status=''
while ((SECONDS - start < timeout_seconds)); do
  state="$("$ENGINE" inspect --format '{{.State.Status}}' "$app" 2>/dev/null || true)"
  [[ "$state" == 'running' ]] || { "$ENGINE" logs "$app" >&2; fail "Container saiu com estado: ${state:-desconhecido}."; }
  status="$(curl -s -o /dev/null -w '%{http_code}' "http://127.0.0.1:${port}/" 2>/dev/null || true)"
  [[ "$status" == '200' ]] && break
  sleep 5
done

if [[ "$status" != '200' ]]; then
  "$ENGINE" logs "$app" >&2
  fail "Interface web nao respondeu HTTP 200 em ${timeout_seconds}s (ultimo status: ${status:-nenhum})."
fi

if "$ENGINE" exec "$app" sh -c 'cat /opt/cloudbeaver/workspace/.metadata/.log 2>/dev/null' \
  | grep -q 'ClassNotFoundException'; then
  "$ENGINE" exec "$app" sh -c 'tail -n 80 /opt/cloudbeaver/workspace/.metadata/.log' >&2
  fail 'CloudBeaver registrou ClassNotFoundException durante a inicializacao.'
fi

printf 'Smoke test aprovado: interface web HTTP 200 sem erros de carga de classes.\n'
