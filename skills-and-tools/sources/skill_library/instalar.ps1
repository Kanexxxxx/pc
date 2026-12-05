<#
Instala skills da biblioteca dentro de UM projeto (pasta .claude\skills do projeto).

Exemplos:
  .\instalar.ps1 -Projeto "C:\Users\Kanex\Xinka" -Skills caveman,defuddle
  .\instalar.ps1 -Projeto "C:\Users\Kanex\Xinka" -Pacote xinka
  .\instalar.ps1 -Buscar blender          # procura no catálogo
#>
param(
    [string]$Projeto,
    [string[]]$Skills = @(),
    [string[]]$Agentes = @(),
    [string]$Pacote,
    [string]$Buscar
)
$lib = $PSScriptRoot
$Skills  = @($Skills  | ForEach-Object { $_ -split ',' } | Where-Object { $_.Trim() })
$Agentes = @($Agentes | ForEach-Object { $_ -split ',' } | Where-Object { $_.Trim() })

if ($Projeto -and $Agentes) {
    $destA = Join-Path $Projeto ".claude\agents"
    New-Item -ItemType Directory -Force $destA | Out-Null
    foreach ($a in $Agentes) {
        $a = $a.Trim() -replace '\.md$', ''
        $origem = Join-Path "$lib\agentes" "$a.md"
        if (-not (Test-Path $origem)) { Write-Host "AGENTE NAO EXISTE na biblioteca: $a"; continue }
        if (Test-Path (Join-Path $destA "$a.md")) { Write-Host "agente ja instalado: $a"; continue }
        Copy-Item $origem (Join-Path $destA "$a.md")
        Write-Host "agente instalado: $a"
    }
    if (-not $Skills -and -not $Pacote) { return }
}

if ($Buscar) {
    Select-String -Path "$lib\CATALOGO.md" -Pattern $Buscar -SimpleMatch | ForEach-Object { $_.Line }
    return
}
if (-not $Projeto -or -not (Test-Path $Projeto)) { throw "Informe -Projeto com uma pasta que exista." }
if ($Pacote) {
    $arq = "$lib\pacotes\$Pacote.txt"
    if (-not (Test-Path $arq)) { throw "Pacote não encontrado: $arq" }
    $Skills += Get-Content $arq | Where-Object { $_ -and -not $_.StartsWith('#') }
}
if (-not $Skills) { throw "Informe -Skills ou -Pacote." }

$dest = Join-Path $Projeto ".claude\skills"
New-Item -ItemType Directory -Force $dest | Out-Null
foreach ($s in $Skills) {
    $s = $s.Trim()
    $origem = Join-Path "$lib\skills" $s
    if (-not (Test-Path $origem)) { Write-Host "NAO EXISTE na biblioteca: $s"; continue }
    if (Test-Path (Join-Path $dest $s)) { Write-Host "ja instalada: $s"; continue }
    Copy-Item -Recurse $origem (Join-Path $dest $s)
    Write-Host "instalada: $s"
}
Write-Host "Reinicie a sessao do Claude no projeto para carregar as skills novas."
