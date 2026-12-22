#!/usr/bin/env bash
set -Eeuo pipefail

usage() {
  cat <<'EOF'
Valida uma imagem Playwright E2E ja construida.

Dependencias:
  Bash 4.4+ e Docker 24+ ou Podman 4+.
  CONTAINER_RUNTIME=docker|podman forca o runtime; sem ela, usa o que tem a imagem local.

Uso:
  smoke-test.sh --image REFERENCIA
  smoke-test.sh --help
EOF
}

fail() {
  printf 'erro: %s; consulte --help\n' "$1" >&2
  exit 1
}

image_ref=""
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
CONTEXT_DIR="$(dirname -- "$SCRIPT_DIR")"
PYPROJECT_PATH="$CONTEXT_DIR/pyproject.toml"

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
[[ -f "$PYPROJECT_PATH" ]] || fail "pyproject.toml nao encontrado em $PYPROJECT_PATH"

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
    if command -v "$candidate" >/dev/null 2>&1 && "$candidate" image inspect "$image_ref" >/dev/null 2>&1; then
      ENGINE="$candidate"
      return 0
    fi
  done
  fail "imagem local nao encontrada no Docker nem no Podman: $image_ref"
}
select_engine

"$ENGINE" image inspect "$image_ref" >/dev/null 2>&1 || fail "imagem local nao encontrada"

entrypoint="$("$ENGINE" image inspect --format '{{json .Config.Entrypoint}}' "$image_ref")"
[[ "$entrypoint" == '["uv","run","--frozen","pytest","--confcutdir=/app"]' ]] || fail "entrypoint inesperado"

expected_pytest_version="$(sed -n 's/^[[:space:]]*"pytest==\([^"[:space:]]*\)".*/\1/p' "$PYPROJECT_PATH" | head -n 1)"
[[ -n "$expected_pytest_version" ]] || fail "pytest nao encontrado no pyproject.toml"

version_output="$("$ENGINE" run --rm --entrypoint uv "$image_ref" run --frozen pytest --version)"
[[ "$version_output" == pytest\ $expected_pytest_version* ]] || fail "versao pytest inesperada: $version_output (esperada: pytest $expected_pytest_version)"

echo "Smoke test concluido: $image_ref"