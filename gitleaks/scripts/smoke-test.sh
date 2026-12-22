#!/usr/bin/env bash
set -Eeuo pipefail

usage() {
  cat <<'EOF'
Valida uma imagem Gitleaks ja construida: entrypoint, versao, scan de
diretorio e scan de historico Git (repositorio temporario limpo e com um token
falso gerado na execucao), sempre com mounts somente leitura.

Dependencias:
  Bash 4.4+, Git e Docker 24+ ou Podman 4+. CONTAINER_RUNTIME=docker|podman
  forca um runtime; sem ele usa docker.exe, docker ou podman, nessa ordem.

Uso:
  smoke-test.sh --image REFERENCIA
  smoke-test.sh --help

Parametros:
  --image REFERENCIA  Imagem local que sera validada.
  -h, --help          Exibe esta ajuda e encerra.

Exemplo:
  bash gitleaks/scripts/smoke-test.sh --image local/gitleaks:test
  CONTAINER_RUNTIME=podman bash gitleaks/scripts/smoke-test.sh --image local/gitleaks:test
EOF
}

fail() {
  printf 'erro: %s; consulte --help\n' "$1" >&2
  exit 1
}

image_ref=""
while (($# > 0)); do
  case "$1" in
    --image)
      (($# >= 2)) || fail "--image exige uma referencia"
      image_ref="$2"
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      fail "argumento desconhecido: $1"
      ;;
  esac
done

[[ -n "$image_ref" ]] || fail "--image e obrigatorio"
command -v git >/dev/null 2>&1 || fail "Git nao foi encontrado"
case "${CONTAINER_RUNTIME:-}" in
  docker|podman)
    command -v "$CONTAINER_RUNTIME" >/dev/null 2>&1 || fail "$CONTAINER_RUNTIME nao foi encontrado"
    DOCKER_COMMAND="$CONTAINER_RUNTIME"
    ;;
  "")
    if command -v docker.exe >/dev/null 2>&1; then
      DOCKER_COMMAND=docker.exe
    elif command -v docker >/dev/null 2>&1; then
      DOCKER_COMMAND=docker
    elif command -v podman >/dev/null 2>&1; then
      DOCKER_COMMAND=podman
    else
      fail "Docker 24+ ou Podman 4+ nao foi encontrado"
    fi
    ;;
  *) fail "CONTAINER_RUNTIME invalido: $CONTAINER_RUNTIME (use docker ou podman)" ;;
esac

"$DOCKER_COMMAND" image inspect "$image_ref" >/dev/null 2>&1 || fail "imagem local nao encontrada: $image_ref"

entrypoint="$("$DOCKER_COMMAND" image inspect --format '{{json .Config.Entrypoint}}' "$image_ref")"
[[ "$entrypoint" == '["gitleaks"]' ]] || fail "entrypoint inesperado: $entrypoint"

version_output="$("$DOCKER_COMMAND" run --rm --read-only "$image_ref" version)"
[[ "$version_output" == *"v8.30.1"* ]] || fail "versao Gitleaks inesperada: $version_output"

host_path() {
  local path="$1"
  if command -v wslpath >/dev/null 2>&1; then
    wslpath -w "$path"
  elif command -v cygpath >/dev/null 2>&1; then
    cygpath -w "$path"
  else
    printf '%s\n' "$path"
  fi
}

script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
repository_root="$(cd -- "$script_dir/.." && pwd)"

"$DOCKER_COMMAND" run --rm --read-only \
  --volume "$(host_path "$repository_root"):/repo:ro" \
  "$image_ref" \
  dir --redact /repo >/dev/null

# Historico Git: exige o binario git e safe.directory na imagem, porque o clone
# montado pertence ao usuario do host e o container roda como root.
work_dir="$(mktemp -d)"
trap 'rm -rf -- "$work_dir"' EXIT
history_repo="$work_dir/repo"
git init -q "$history_repo"
printf 'conteudo sem segredo\n' >"$history_repo/LEIAME.txt"
git -C "$history_repo" add LEIAME.txt
git -C "$history_repo" -c user.name=smoke -c user.email=smoke@example.invalid \
  commit -q -m "arquivo limpo"

scan_history() {
  "$DOCKER_COMMAND" run --rm --read-only \
    --volume "$(host_path "$history_repo"):/repo:ro" \
    --workdir /repo \
    "$image_ref" \
    git --redact --no-banner --log-opts=--all . 2>&1
}

history_output="$(scan_history)" || fail "scan de historico limpo falhou: $history_output"
[[ "$history_output" == *"1 commits scanned"* ]] || fail "scan de historico nao leu os commits: $history_output"

# Token falso no formato de PAT do GitHub, gerado agora e descartado no final.
# Leitura finita: tr sobre /dev/urandom com head quebraria por SIGPIPE com pipefail.
random_chars="$(head -c 1024 /dev/urandom | LC_ALL=C tr -dc 'A-Za-z0-9')"
((${#random_chars} >= 36)) || fail "nao foi possivel gerar o token falso"
fake_token="ghp_${random_chars:0:36}"
printf 'token=%s\n' "$fake_token" >"$history_repo/config.txt"
git -C "$history_repo" add config.txt
git -C "$history_repo" -c user.name=smoke -c user.email=smoke@example.invalid \
  commit -q -m "token falso"

history_status=0
history_output="$(scan_history)" || history_status=$?
[[ "$history_status" == 1 && "$history_output" == *"leaks found: 1"* ]] ||
  fail "scan de historico nao detectou o token falso (codigo $history_status)"
[[ "$history_output" != *"$fake_token"* ]] || fail "--redact nao ocultou o token falso"

echo "Smoke test concluido: $image_ref"
