#!/usr/bin/env bash
set -Eeuo pipefail

readonly default_image='lzocateli/cloudbeaver:26.1.4-v1'
image="$default_image"
timeout_seconds=300

show_help() {
  cat <<'HELP'
Uso: smoke-test.sh [--image IMAGEM] [--timeout SEGUNDOS] [--help]

Sobe a imagem CloudBeaver com workspace vazio, aguarda a interface web responder
HTTP 200 na porta 8978 e falha se o servidor registrar erro de carga de classes
OSGi (por exemplo, jar substituido dentro de um bundle). O container de teste e
removido ao terminar.

Dependencias: Bash 4+, curl e Docker Engine com daemon acessivel.

Opcoes:
  --image IMAGEM       Imagem local a testar (padrao: lzocateli/cloudbeaver:26.1.4-v1)
  --timeout SEGUNDOS   Limite para a interface responder (padrao: 300)
  -h, --help           Exibe esta ajuda sem acessar o Docker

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

command -v docker >/dev/null || fail 'Docker CLI nao encontrado.'
command -v curl >/dev/null || fail 'curl nao encontrado.'
docker info >/dev/null 2>&1 || fail 'Docker daemon inacessivel.'

app="cloudbeaver-smoke-${RANDOM}${RANDOM}"

cleanup() {
  docker rm --force "$app" >/dev/null 2>&1 || true
}
trap cleanup EXIT

docker run --detach --name "$app" --publish 127.0.0.1::8978 "$image" >/dev/null
port="$(docker port "$app" 8978/tcp | head -n 1 | sed 's/.*://')"
[[ "$port" =~ ^[0-9]+$ ]] || fail 'Nao foi possivel descobrir a porta publicada.'

start=$SECONDS
status=''
while ((SECONDS - start < timeout_seconds)); do
  state="$(docker inspect --format '{{.State.Status}}' "$app" 2>/dev/null || true)"
  [[ "$state" == 'running' ]] || { docker logs "$app" >&2; fail "Container saiu com estado: ${state:-desconhecido}."; }
  status="$(curl -s -o /dev/null -w '%{http_code}' "http://127.0.0.1:${port}/" 2>/dev/null || true)"
  [[ "$status" == '200' ]] && break
  sleep 5
done

if [[ "$status" != '200' ]]; then
  docker logs "$app" >&2
  fail "Interface web nao respondeu HTTP 200 em ${timeout_seconds}s (ultimo status: ${status:-nenhum})."
fi

if docker exec "$app" sh -c 'cat /opt/cloudbeaver/workspace/.metadata/.log 2>/dev/null' \
  | grep -q 'ClassNotFoundException'; then
  docker exec "$app" sh -c 'tail -n 80 /opt/cloudbeaver/workspace/.metadata/.log' >&2
  fail 'CloudBeaver registrou ClassNotFoundException durante a inicializacao.'
fi

printf 'Smoke test aprovado: interface web HTTP 200 sem erros de carga de classes.\n'
