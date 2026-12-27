#!/usr/bin/env bash
set -Eeuo pipefail

readonly default_image='docker.io/lzocateli/stalwart:v1.3.2-v1'
image="$default_image"
timeout_seconds=120

show_help() {
  cat <<'HELP'
Uso: smoke-test.sh [--image IMAGEM] [--timeout SEGUNDOS] [--help]

Sobe o Stalwart em modo de recuperação (só a API de gestão em HTTP 8080, sem serviços de
e-mail) com um RocksDB vazio e confere:
  - o processo roda como 2000:2000 (sem root);
  - /healthz/live responde HTTP 200;
  - o stalwart-cli embutido autentica e lista o esquema (describe Domain).
A senha de administração é aleatória e só existe durante o teste. O container sobe com
--rm e é parado no fim.

Dependências: Bash 4+, curl e Docker Engine ou Podman 4+.
CONTAINER_RUNTIME=docker|podman força o runtime; sem ela, usa o que tem a imagem local.

Opções:
  --image IMAGEM       Imagem local a testar (padrão: lzocateli/stalwart:v1.3.2-v1)
  --timeout SEGUNDOS   Limite para a API responder (padrão: 120)
  -h, --help           Exibe esta ajuda sem acessar o runtime

Exemplo:
  bash stalwart/scripts/smoke-test.sh --image localhost/stalwart:teste

Documentação: stalwart/README.md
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
command -v curl >/dev/null || fail 'curl não encontrado.'

app="stalwart-smoke-${RANDOM}${RANDOM}"
admin_password="$(od -An -N18 -tx1 /dev/urandom | tr -d ' \n')"

cleanup() {
  "$ENGINE" stop --time 5 "$app" >/dev/null 2>&1 || true
}
trap cleanup EXIT

# config.json mínimo da documentação (declarative deployments): só o data store.
"$ENGINE" run --rm --detach --name "$app" --publish 127.0.0.1::8080 \
  --env STALWART_RECOVERY_MODE=1 \
  --env "STALWART_RECOVERY_ADMIN=admin:${admin_password}" \
  --entrypoint /bin/sh "$image" \
  -c 'printf "%s\n" "{\"@type\":\"RocksDb\",\"path\":\"/var/lib/stalwart/\"}" > /etc/stalwart/config.json && exec stalwart --config /etc/stalwart/config.json' \
  >/dev/null

port="$("$ENGINE" port "$app" 8080/tcp | head -n 1 | sed 's/.*://')"
[[ "$port" =~ ^[0-9]+$ ]] || fail 'Não foi possível descobrir a porta publicada.'

uid="$("$ENGINE" exec "$app" id -u)"
[[ "$uid" == 2000 ]] || fail "o processo deveria rodar como 2000, roda como ${uid}"

start=$SECONDS
status=''
while ((SECONDS - start < timeout_seconds)); do
  status="$(curl -s -o /dev/null -w '%{http_code}' "http://127.0.0.1:${port}/healthz/live" 2>/dev/null || true)"
  [[ "$status" == '200' ]] && break
  sleep 2
done
if [[ "$status" != '200' ]]; then
  "$ENGINE" logs "$app" >&2 || true
  fail "/healthz/live não respondeu HTTP 200 em ${timeout_seconds}s (último status: ${status:-nenhum})."
fi

"$ENGINE" exec --env HOME=/tmp --env "STALWART_PASSWORD=${admin_password}" "$app" \
  stalwart-cli --url http://127.0.0.1:8080 --user admin describe Domain | grep -q 'dkimManagement' \
  || fail 'stalwart-cli não conseguiu descrever o objeto Domain.'

printf 'Smoke test aprovado: Stalwart sem root, saudável e stalwart-cli funcional.\n'
