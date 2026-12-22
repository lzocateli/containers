#!/usr/bin/env bash
set -Eeuo pipefail

usage() {
  cat <<'EOF'
Valida uma imagem browser-e2e ja construida.

Dependencias:
  Bash 4.4+ e Docker 24+ ou Podman 4+.
  CONTAINER_RUNTIME=docker|podman forca o runtime; sem ela, usa o que tem a imagem local.

Uso:
  smoke-test.sh --image REFERENCIA
  smoke-test.sh --help

Parametros:
  --image REFERENCIA  Imagem local que sera validada.
  -h, --help          Exibe esta ajuda e encerra.

Exemplo:
  bash browser-e2e/scripts/smoke-test.sh --image local/browser-e2e:test

Documentacao: browser-e2e/README.md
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

"$ENGINE" image inspect "$image_ref" >/dev/null 2>&1 || fail "imagem local nao encontrada: $image_ref"

user="$("$ENGINE" image inspect --format '{{.Config.User}}' "$image_ref")"
[[ -n "$user" && "$user" != "root" && "$user" != "0" && "$user" != 0:* ]] || fail "imagem executa como root: '$user'"

"$ENGINE" run --rm "$image_ref" bash -c '
set -e
playwright --version | grep -q "1\.65\.0"
google-chrome --version
microsoft-edge --version
"$BRAVE_EXECUTABLE" --version
"$FIREFOX_EXECUTABLE" --version
"$FIREFOX_ESR_EXECUTABLE" --version | grep -q esr
geckodriver --version | grep -q "0\.37\.1"
node -e "require(\"selenium-webdriver\")"' || fail "navegadores ou ferramentas ausentes"

"$ENGINE" run --rm --ipc=host "$image_ref" node -e '
const { chromium } = require("playwright");
(async () => {
  for (const channel of ["chrome", "msedge"]) {
    const browser = await chromium.launch({ channel });
    const page = await browser.newPage();
    await page.setContent("<title>ok</title>");
    if ((await page.title()) !== "ok") throw new Error(channel);
    await browser.close();
  }
  const brave = await chromium.launch({ executablePath: process.env.BRAVE_EXECUTABLE });
  await brave.close();
})().catch((e) => { console.error(e); process.exit(1); });' || fail "Playwright nao abriu Chrome, Edge ou Brave"

script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
if command -v wslpath >/dev/null 2>&1; then
  mount_dir="$(wslpath -w "$script_dir")"
elif command -v cygpath >/dev/null 2>&1; then
  mount_dir="$(cygpath -w "$script_dir")"
else
  mount_dir="$script_dir"
fi

# Chromium (Chrome for Testing), Edge e Brave precisam carregar extensao MV3 por linha de comando;
# o Chrome de marca deixou de aceitar --load-extension na versao 137 e e apenas informativo.
"$ENGINE" run --rm --ipc=host --volume "$mount_dir:/probe:ro" "$image_ref" \
  node /probe/probe-extensions.mjs --extension /probe/fixtures/mv3-extension --require chromium,msedge,brave \
  || fail "Chromium, Edge ou Brave nao carregou a extensao MV3"

echo "Smoke test concluido: $image_ref"
