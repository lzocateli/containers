<#
.SYNOPSIS
    Funções para usar Docker ou Podman com os mesmos comandos (PowerShell 7, Windows ou Linux).

.DESCRIPTION
    Carregue com dot-source:  . ./tools/scripts/lib/ContainerRuntime.ps1

    Resolve-ContainerRuntime  devolve 'podman' ou 'docker'. 'auto' (padrão) usa o Podman se
                              existir, senão o Docker. $env:CONTAINER_RUNTIME ou -Requested
                              forçam um deles. Mesmas regras de container-runtime.bash.
    compose                   executa '<runtime> compose' com os argumentos recebidos, por
                              exemplo: compose -f compose.check.yaml run --rm ansible yamllint .
                              Com Podman, usa o provedor podman-compose (sem socket) quando ele
                              existe e $env:PODMAN_COMPOSE_PROVIDER não foi definida; o plugin
                              docker-compose exige o socket do Podman ativo.

    Não usa privilégios administrativos, não baixa imagens e não grava arquivos.
#>

function Resolve-ContainerRuntime {
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [string]$Requested = $(if ($env:CONTAINER_RUNTIME) { $env:CONTAINER_RUNTIME } else { 'auto' })
    )

    switch ($Requested) {
        'auto' {
            foreach ($candidate in 'podman', 'docker') {
                if (Get-Command $candidate -ErrorAction SilentlyContinue) { return $candidate }
            }
            throw 'Nem podman nem docker foram encontrados no PATH.'
        }
        { $_ -in 'podman', 'docker' } {
            if (-not (Get-Command $Requested -ErrorAction SilentlyContinue)) {
                throw "$Requested não foi encontrado no PATH."
            }
            return $Requested
        }
        default { throw "Runtime inválido: $Requested (use auto, podman ou docker)." }
    }
}

function compose {
    $runtime = Resolve-ContainerRuntime
    if ($runtime -eq 'podman' -and -not $env:PODMAN_COMPOSE_PROVIDER -and
        (Get-Command podman-compose -ErrorAction SilentlyContinue)) {
        $env:PODMAN_COMPOSE_PROVIDER = 'podman-compose'
    }
    & $runtime compose @args
}
