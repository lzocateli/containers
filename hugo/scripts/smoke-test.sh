#!/usr/bin/env bash
set -Eeuo pipefail

usage() {
  cat <<'EOF'
Valida funcionalmente uma imagem Hugo Extended já construída.

Dependências:
  Bash 4.4+ e Docker 24+ ou Podman 4+.
  CONTAINER_RUNTIME=docker|podman forca o runtime; sem ela, usa o que tem a imagem local.

Uso:
  smoke-test.sh --image REFERENCIA
  smoke-test.sh -h | --help

Parâmetros:
  --image REFERENCIA  Imagem local que será validada, sem valor padrão.
  -h, --help          Exibe esta ajuda e encerra sem executar testes.

Exemplo:
  bash hugo/scripts/smoke-test.sh --image local/hugo:test

Documentação:
  hugo/README.md#validação
EOF
}

fail() {
  echo "erro: $1; consulte --help" >&2
  exit 1
}

image_ref=""
while (($# > 0)); do
  case "$1" in
    --image)
      (($# >= 2)) || fail "--image exige uma referência"
      image_ref="$2"
      shift 2
      ;;
    -h | --help)
      usage
      exit 0
      ;;
    *)
      fail "argumento desconhecido: $1"
      ;;
  esac
done

[[ -n "$image_ref" ]] || fail "--image é obrigatório"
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
"$ENGINE" image inspect "$image_ref" >/dev/null 2>&1 || fail "imagem local não encontrada: $image_ref"

script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
fixture_dir="$(cd -- "$script_dir/../tests/fixture" && pwd)"
fixture_mount="$fixture_dir"
if [[ "$(uname -s)" == MINGW* || "$(uname -s)" == MSYS* ]]; then
  fixture_mount="$(cygpath -w "$fixture_dir")"
  export MSYS_NO_PATHCONV=1
fi

output_volume="hugo-smoke-${RANDOM}-$$"
"$ENGINE" volume create "$output_volume" >/dev/null
trap '"$ENGINE" volume rm --force "$output_volume" >/dev/null 2>&1 || true' EXIT

configured_user="$("$ENGINE" image inspect --format '{{.Config.User}}' "$image_ref")"
[[ "$configured_user" == "hugo" ]] || fail "usuário padrão inesperado: ${configured_user:-root}"

version_output="$("$ENGINE" run --rm --read-only "$image_ref" version)"
[[ "$version_output" =~ ^hugo\ v[0-9]+\.[0-9]+\.[0-9]+ ]] || fail "versão Hugo inesperada: $version_output"
[[ "$version_output" == *"extended"* ]] || fail "a edição Hugo Extended é obrigatória"

# O label de versão (exts-<versão>-dev.<commit>-vN) precisa descrever o Hugo empacotado:
# um digest de base atualizado sem renomear a tag faria o nome mentir sobre o conteúdo.
image_version="$("$ENGINE" image inspect --format '{{index .Config.Labels "org.opencontainers.image.version"}}' "$image_ref")"
if [[ "$image_version" =~ ^exts-([0-9]+\.[0-9]+\.[0-9]+)-dev\.([0-9a-f]{7,})-v[0-9]+$ ]]; then
  [[ "$version_output" == *"v${BASH_REMATCH[1]}-DEV-${BASH_REMATCH[2]}"* ]] ||
    fail "label $image_version não corresponde ao Hugo empacotado: $version_output"
fi

runtime_uid="$("$ENGINE" run --rm --read-only --entrypoint id "$image_ref" -u)"
runtime_gid="$("$ENGINE" run --rm --read-only --entrypoint id "$image_ref" -g)"
"$ENGINE" run --rm \
  --user 0:0 \
  --volume "$output_volume:/out" \
  --entrypoint /bin/sh \
  "$image_ref" \
  -c "chown $runtime_uid:$runtime_gid /out"

"$ENGINE" run --rm \
  --read-only \
  --tmpfs /tmp:rw,nosuid,nodev,noexec,size=64m \
  --volume "$fixture_mount:/src:ro" \
  --volume "$output_volume:/out:rw" \
  "$image_ref" \
  --source /src \
  --destination /out \
  --cleanDestinationDir \
  --noBuildLock \
  --minify

"$ENGINE" run --rm \
  --read-only \
  --volume "$output_volume:/out:ro" \
  --entrypoint /bin/sh \
  "$image_ref" \
  -c 'test -f /out/index.html && grep -Fq "<title>Hugo Extended smoke test</title>" /out/index.html && find /out -type f -name "main.min.*.css" -print -quit | grep -q .' \
  || fail "os artefatos HTML e CSS esperados não foram gerados"

echo "Smoke test concluído: $image_ref"