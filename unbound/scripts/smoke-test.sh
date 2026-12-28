#!/usr/bin/env bash
set -Eeuo pipefail

readonly default_image='docker.io/lzocateli/unbound:1.26.3-v2'
image="$default_image"
timeout_seconds=60

show_help() {
  cat <<'HELP'
Uso: smoke-test.sh [--image IMAGEM] [--timeout SEGUNDOS] [--help]

Sobe o unbound sem rede e confere:
  - o processo roda como 10053 (sem root);
  - a configuração passa no unbound-checkconf e tem harden-referral-path: no;
  - a porta 5353 responde (zona local "localhost") em UDP e em TCP;
  - a versão fica oculta (hide-version).
O container sobe com --rm e é parado no fim.

Dependências: Bash 4+ e Docker Engine ou Podman 4+.
CONTAINER_RUNTIME=docker|podman força o runtime; sem ela, usa o que tem a imagem local.

Opções:
  --image IMAGEM       Imagem local a testar (padrão: lzocateli/unbound:1.26.3-v2)
  --timeout SEGUNDOS   Limite para o unbound responder (padrão: 60)
  -h, --help           Exibe esta ajuda sem acessar o runtime

Exemplo:
  bash unbound/scripts/smoke-test.sh --image localhost/unbound:teste

Documentação: unbound/README.md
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

app="unbound-smoke-${RANDOM}${RANDOM}"

cleanup() {
  "$ENGINE" stop --time 5 "$app" >/dev/null 2>&1 || true
}
trap cleanup EXIT

"$ENGINE" run --rm --detach --name "$app" --network none "$image" >/dev/null

uid="$("$ENGINE" exec "$app" id -u)"
[[ "$uid" == 10053 ]] || fail "o processo deveria rodar como 10053, roda como ${uid}"

"$ENGINE" exec "$app" unbound-checkconf /etc/unbound/unbound.conf >/dev/null \
  || fail 'unbound-checkconf reprovou a configuração.'
# Com yes, domínios cujos NS ficam em zona assinada com ECDSA (Cloudflare) davam SERVFAIL.
referral_path="$("$ENGINE" exec "$app" unbound-checkconf -o harden-referral-path /etc/unbound/unbound.conf)"
[[ "$referral_path" == no ]] || fail "harden-referral-path deve ser no (veio: $referral_path)."

start=$SECONDS
answer=''
while ((SECONDS - start < timeout_seconds)); do
  answer="$("$ENGINE" exec "$app" drill -p 5353 @127.0.0.1 localhost A 2>/dev/null || true)"
  [[ "$answer" == *'127.0.0.1'* ]] && break
  sleep 2
done
[[ "$answer" == *'127.0.0.1'* ]] || { "$ENGINE" logs "$app" >&2 || true; fail 'unbound não respondeu em UDP 5353.'; }

tcp_answer="$("$ENGINE" exec "$app" drill -t -p 5353 @127.0.0.1 localhost A 2>/dev/null || true)"
[[ "$tcp_answer" == *'127.0.0.1'* ]] || fail 'unbound não respondeu em TCP 5353.'

version_answer="$("$ENGINE" exec "$app" drill -p 5353 @127.0.0.1 version.bind CH TXT 2>/dev/null || true)"
[[ "$version_answer" != *'unbound 1.'* ]] || fail 'a versão do unbound está exposta (hide-version).'

printf 'Smoke test aprovado: unbound sem root, UDP e TCP na 5353, versão oculta.\n'
