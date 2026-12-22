# shellcheck shell=bash
# Funções comuns para rodar o executor Ansible com Docker ou Podman, com o mesmo resultado.
#
# Uso (em scripts Bash 5.1+):
#   source "<repo>/tools/scripts/lib/container-runtime.bash"
#   runtime="$(container_runtime_detect "${CONTAINER_RUNTIME:-auto}")" || exit 3
#   mapfile -t args < <(container_runtime_user_args "$runtime")
#   "$runtime" run --rm "${args[@]}" ...
#
# Detecção: "auto" usa o Podman se existir, senão o Docker; "podman" ou "docker" forçam um
# deles. Em ambos os casos o container roda com o UID/GID do usuário do host, para que os
# arquivos gravados em volumes fiquem com o dono certo e a chave SSH (0600) seja legível:
#   Podman rootless: --userns=keep-id --user UID:GID
#   Docker:          --user UID:GID
# Não usa sudo e não baixa imagens.

# Imprime "podman" ou "docker". Retorna 2 para valor inválido e 3 quando nada está instalado.
container_runtime_detect() {
    local requested="${1:-auto}"
    case "$requested" in
    auto)
        if command -v podman >/dev/null 2>&1; then
            printf 'podman\n'
        elif command -v docker >/dev/null 2>&1; then
            printf 'docker\n'
        else
            printf 'nem podman nem docker encontrados no PATH\n' >&2
            return 3
        fi
        ;;
    podman | docker)
        if ! command -v "$requested" >/dev/null 2>&1; then
            printf '%s nao encontrado no PATH\n' "$requested" >&2
            return 3
        fi
        printf '%s\n' "$requested"
        ;;
    *)
        printf 'runtime invalido: %s (use auto, podman ou docker)\n' "$requested" >&2
        return 2
        ;;
    esac
}

# Um argumento por linha: identidade do usuário do host dentro do container.
container_runtime_user_args() {
    local runtime="$1"
    if [[ "$runtime" == podman ]]; then
        printf '%s\n' --userns=keep-id
    fi
    printf '%s\n' --user "$(id -u):$(id -g)"
}

# Imprime o ID (sha256:...) de uma imagem local; retorna 1 se ela não existir.
container_runtime_image_id() {
    local runtime="$1" image="$2" id
    id="$("$runtime" image inspect --format '{{.Id}}' "$image" 2>/dev/null)" || return 1
    [[ -n "$id" ]] || return 1
    [[ "$id" == sha256:* ]] || id="sha256:${id}"
    printf '%s\n' "$id"
}
