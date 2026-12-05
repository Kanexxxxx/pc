[CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'Medium')]
param(
    [switch]$RestoreCodexManaged,
    [switch]$OverwriteExisting
)

$ErrorActionPreference = 'Stop'
$bundleRoot = Join-Path $PSScriptRoot 'skills-and-tools\sources'
if (-not (Test-Path -LiteralPath $bundleRoot -PathType Container)) {
    throw "Pasta do pacote não encontrada: $bundleRoot"
}

$targets = @(
    [pscustomobject]@{ Name = 'skill_library'; Destination = Join-Path $HOME 'Skills-Biblioteca' },
    [pscustomobject]@{ Name = 'agents_skills'; Destination = Join-Path $HOME '.agents\skills' },
    [pscustomobject]@{ Name = 'agents_agents'; Destination = Join-Path $HOME '.agents\agents' }
)
if ($RestoreCodexManaged) {
    $targets += @(
        [pscustomobject]@{ Name = 'codex_skills'; Destination = Join-Path $HOME '.codex\skills' },
        [pscustomobject]@{ Name = 'codex_agents'; Destination = Join-Path $HOME '.codex\agents' },
        [pscustomobject]@{ Name = 'codex_plugin_cache'; Destination = Join-Path $HOME '.codex\plugins\cache' }
    )
}

$planned = 0
$copied = 0
$existingSkipped = 0
foreach ($target in $targets) {
    $sourceRoot = Join-Path $bundleRoot $target.Name
    if (-not (Test-Path -LiteralPath $sourceRoot -PathType Container)) {
        Write-Warning "Origem ausente no pacote; ignorada: $($target.Name)"
        continue
    }
    $sourceRoot = (Resolve-Path -LiteralPath $sourceRoot).Path.TrimEnd('\')

    Get-ChildItem -LiteralPath $sourceRoot -File -Recurse -Force | ForEach-Object {
        $sourceFile = $_
        $relativePath = $sourceFile.FullName.Substring($sourceRoot.Length).TrimStart('\')
        $destinationFile = Join-Path $target.Destination $relativePath
        if ((Test-Path -LiteralPath $destinationFile -PathType Leaf) -and -not $OverwriteExisting) {
            $existingSkipped++
            return
        }

        $planned++
        if ($PSCmdlet.ShouldProcess($destinationFile, "Restaurar arquivo de $($target.Name)")) {
            $parent = Split-Path -Parent $destinationFile
            New-Item -ItemType Directory -Path $parent -Force | Out-Null
            Copy-Item -LiteralPath $sourceFile.FullName -Destination $destinationFile -Force
            $copied++
        }
    }
}

Write-Host "Arquivos previstos: $planned; copiados: $copied; existentes ignorados: $existingSkipped."
Write-Warning 'O pacote omite 22 arquivos sinalizados por possível conteúdo sensível. Consulte skills-tools-secret-scan.csv, que registra apenas caminhos e regras, sem valores.'
if (-not $RestoreCodexManaged) {
    Write-Host 'O conteúdo gerenciado pelo Codex foi ignorado. Para incluí-lo, use -RestoreCodexManaged.'
}
