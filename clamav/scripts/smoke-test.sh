#!/usr/bin/env bash
set -Eeuo pipefail

readonly default_image='docker.io/lzocateli/clamav:1.5.5-v1'
image="$default_image"
timeout_seconds=600

show_help() {
  cat <<'HELP'
Uso: smoke-test.sh [--image IMAGEM] [--timeout SEGUNDOS] [--help]

Sobe o ClamAV sem rede, com as assinaturas embutidas na imagem (freshclam desligado), e
confere:
  - o processo roda como 1000 (sem root);
  - o clamd responde PING e detecta o arquivo de teste EICAR (montado em tempo de execução);
  - o clamav-milter escuta na porta 7357.
O container sobe com --rm e é parado no fim.

Dependências: Bash 4+ e Docker Engine ou Podman 4+.
CONTAINER_RUNTIME=docker|podman força o runtime; sem ela, usa o que tem a imagem local.

Opções:
  --image IMAGEM       Imagem local a testar (padrão: lzocateli/clamav:1.5.5-v1)
  --timeout SEGUNDOS   Limite para o clamd carregar as assinaturas (padrão: 600)
  -h, --help           Exibe esta ajuda sem acessar o runtime

Exemplo:
  bash clamav/scripts/smoke-test.sh --image localhost/clamav:teste

Documentação: clamav/README.md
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

app="clamav-smoke-${RANDOM}${RANDOM}"

cleanup() {
  "$ENGINE" stop --time 5 "$app" >/dev/null 2>&1 || true
}
trap cleanup EXIT

"$ENGINE" run --rm --detach --name "$app" --network none \
  --env CLAMAV_NO_FRESHCLAMD=true "$image" >/dev/null

uid="$("$ENGINE" exec "$app" id -u)"
[[ "$uid" == 1000 ]] || fail "o processo deveria rodar como 1000, roda como ${uid}"

start=$SECONDS
ready=false
while ((SECONDS - start < timeout_seconds)); do
  state="$("$ENGINE" inspect --format '{{.State.Status}}' "$app" 2>/dev/null || true)"
  [[ "$state" == 'running' ]] || fail "Container saiu com estado: ${state:-desconhecido}."
  if "$ENGINE" exec "$app" /usr/local/bin/clamdcheck.sh >/dev/null 2>&1; then
    ready=true
    break
  fi
  sleep 5
done
if [[ "$ready" != true ]]; then
  "$ENGINE" logs "$app" >&2 || true
  fail "clamd não respondeu PING em ${timeout_seconds}s."
fi

# A assinatura de teste EICAR é montada aqui, em partes, para que o arquivo do repositório não
# seja ele próprio detectado por antivírus.
# shellcheck disable=SC2016 # literal: o $ faz parte da assinatura EICAR
eicar_a='X5O!P%@AP[4\PZX54(P^)7CC)7}$EICAR'
# shellcheck disable=SC2016
eicar_b='-STANDARD-ANTIVIRUS-TEST-FILE!$H+H*'
# clamdscan sai com 1 quando encontra vírus: o resultado vale pela saída, não pelo código.
scan_output="$(printf '%s%s' "$eicar_a" "$eicar_b" \
  | "$ENGINE" exec -i "$app" clamdscan --config-file=/run/clamav/clamd.conf --no-summary --stream - || true)"
[[ "$scan_output" == *'Eicar-Test-Signature FOUND'* ]] || fail 'clamd não detectou o arquivo de teste EICAR.'

milter_up=false
for _ in 1 2 3 4 5 6; do
  if "$ENGINE" exec "$app" bash -c 'exec 3<>/dev/tcp/127.0.0.1/7357' 2>/dev/null; then
    milter_up=true
    break
  fi
  sleep 5
done
[[ "$milter_up" == true ]] || fail 'clamav-milter não escuta na porta 7357.'

printf 'Smoke test aprovado: ClamAV sem root, EICAR detectado e milter na porta 7357.\n'
