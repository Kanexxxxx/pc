#requires -Version 5.1
[CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'Medium')]
param(
    [string]$Destination = (Join-Path $env:USERPROFILE 'Skills-Biblioteca-grok-backup')
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$repo = 'https://github.com/Kanexxxxx/grok.git'
$git = Get-Command git.exe -CommandType Application -ErrorAction SilentlyContinue
if (-not $git) { $git = Get-Command git -ErrorAction SilentlyContinue }
if (-not $git) { throw 'Git não foi encontrado. Instale-o primeiro pelo Restore-PC.ps1 ou WinGet.' }

if (Test-Path -LiteralPath $Destination) {
    if (-not (Test-Path -LiteralPath (Join-Path $Destination '.git'))) {
        throw "O destino já existe e não é um clone Git; não vou sobrescrever: $Destination"
    }
    if ($PSCmdlet.ShouldProcess($Destination, 'Atualizar backup com git pull --ff-only')) {
        & $git.Source -C $Destination pull --ff-only
        if ($LASTEXITCODE -ne 0) { throw 'git pull falhou. Confira a autenticação e o estado do clone.' }
    }
} elseif ($PSCmdlet.ShouldProcess($Destination, 'Clonar o backup privado grok')) {
    $parent = Split-Path -Parent $Destination
    if (-not (Test-Path -LiteralPath $parent)) { New-Item -ItemType Directory -Path $parent -Force | Out-Null }
    $staging = Join-Path $parent ((Split-Path -Leaf $Destination) + '.clone-' + [guid]::NewGuid().ToString('N'))
    & $git.Source clone --depth 1 $repo $staging
    if ($LASTEXITCODE -ne 0) {
        throw 'git clone falhou. O repositório é privado; faça login no GitHub e rode novamente.'
    }
    if (Test-Path -LiteralPath $Destination) { throw "O destino surgiu durante o clone; preservei os arquivos em $staging e não sobrescrevi: $Destination" }
    Move-Item -LiteralPath $staging -Destination $Destination
}

Write-Host "Backup clonado em: $Destination"
Write-Warning 'Este clone preserva o backup organizado em skills/<ecossistema>/<skill>. Ele não substitui automaticamente Skills-Biblioteca: a estrutura é diferente e 200 nomes da biblioteca atual não aparecem no backup. Consulte README_RESTAURACAO.md e skills-ausentes-no-backup-grok.csv antes de instalar skills em projetos.'
