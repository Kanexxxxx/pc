#requires -Version 5.1
[CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'Medium')]
param(
    [switch]$SkipWinGetImport,
    [switch]$UsePinnedWingetVersions,
    [switch]$RestoreNpmGlobalTools,
    [switch]$RestorePython312Packages,
    [switch]$RestorePython314Packages,
    [switch]$UseLatestLanguagePackages
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$root = $PSScriptRoot
$manifestPath = Join-Path $root 'winget-packages.json'
$inventoryPath = Join-Path $root 'programas-pacotes-e-atalhos.csv'
$exceptionsPath = Join-Path $root 'winget-itens-excecao.csv'
$logDirectory = Join-Path $env:LOCALAPPDATA 'PC-Restore\Logs'
$logPath = Join-Path $logDirectory ('restore-{0:yyyyMMdd-HHmmss}.log' -f (Get-Date))
$failures = [System.Collections.Generic.List[string]]::new()
$transcriptStarted = $false

New-Item -ItemType Directory -Path $logDirectory -Force | Out-Null
try {
    Start-Transcript -Path $logPath -Append | Out-Null
    $transcriptStarted = $true
} catch {
    Write-Warning "Não consegui iniciar o log em $logPath. Vou continuar no console."
}

try {
    if (-not (Test-Path -LiteralPath $inventoryPath)) {
        throw "Arquivo de inventário ausente: $inventoryPath"
    }
    $inventory = @(Import-Csv -LiteralPath $inventoryPath)

    if (-not $SkipWinGetImport) {
        if (-not (Test-Path -LiteralPath $manifestPath)) {
            throw "Manifesto WinGet ausente: $manifestPath"
        }
        $winget = Get-Command winget.exe -CommandType Application -ErrorAction SilentlyContinue
        if (-not $winget) {
            $message = 'O WinGet não está disponível. Instale App Installer pela Microsoft Store, abra um novo PowerShell e rode este script novamente.'
            Write-Warning $message
            $failures.Add($message)
        } else {
            $manifest = Get-Content -LiteralPath $manifestPath -Raw | ConvertFrom-Json
            $packageCount = 0
            foreach ($source in $manifest.Sources) { $packageCount += @($source.Packages).Count }

            $wingetArgs = @(
                'import',
                '--import-file', $manifestPath,
                '--accept-source-agreements',
                '--accept-package-agreements',
                '--ignore-unavailable',
                '--disable-interactivity'
            )
            if (-not $UsePinnedWingetVersions) { $wingetArgs += '--ignore-versions' }

            $versionMode = if ($UsePinnedWingetVersions) { 'versões registradas' } else { 'versões atuais disponíveis' }
            if ($PSCmdlet.ShouldProcess("$packageCount pacotes do manifesto", "winget import ($versionMode)")) {
                Write-Host "Importando $packageCount pacotes pelo WinGet."
                $wingetOutput = @(& $winget.Source @wingetArgs 2>&1)
                $wingetExitCode = $LASTEXITCODE
                foreach ($line in $wingetOutput) { Write-Host ([string]$line) }
                if ($wingetExitCode -ne 0) {
                    $message = "winget import terminou com código $wingetExitCode; veja o log e winget-itens-excecao.csv."
                    Write-Warning $message
                    $failures.Add($message)
                } else {
                    Write-Host 'WinGet terminou a importação. Alguns itens podem ter sido ignorados; confira o relatório de exceções.'
                }
            }
        }
    }

    if ($RestoreNpmGlobalTools) {
        $npmRows = @($inventory | Where-Object Categoria -eq 'Pacote npm global')
        if ($npmRows.Count -eq 0) {
            Write-Host 'O inventário não contém pacotes globais npm.'
        } else {
            $npm = Get-Command npm.cmd -CommandType Application -ErrorAction SilentlyContinue
            if (-not $npm) { $npm = Get-Command npm.ps1 -ErrorAction SilentlyContinue }
            if (-not $npm) { $npm = Get-Command npm -ErrorAction SilentlyContinue }
            if (-not $npm) {
                $message = 'npm não está no PATH. Feche e reabra o PowerShell após instalar Node.js e rode novamente com -SkipWinGetImport -RestoreNpmGlobalTools.'
                Write-Warning $message
                $failures.Add($message)
            } else {
                $npmSpecs = @()
                foreach ($row in $npmRows) {
                    if ($row.Nome -notmatch '^@?[A-Za-z0-9._/-]+$' -or $row.Versao -notmatch '^[A-Za-z0-9.+-]+$') {
                        Write-Warning "Pacote npm ignorado por formato inesperado: $($row.Nome)"
                        continue
                    }
                    $npmVersion = if ($UseLatestLanguagePackages) { 'latest' } else { $row.Versao }
                    $npmSpecs += "$($row.Nome)@$npmVersion"
                }
                if ($npmSpecs.Count -gt 0 -and $PSCmdlet.ShouldProcess(($npmSpecs -join ', '), 'npm install --global')) {
                    $npmArgs = @('install', '--global') + $npmSpecs
                    $npmOutput = @(& $npm.Source @npmArgs 2>&1)
                    $npmExitCode = $LASTEXITCODE
                    foreach ($line in $npmOutput) { Write-Host ([string]$line) }
                    if ($npmExitCode -ne 0) {
                        $message = "npm install global terminou com código $npmExitCode. Veja o log; pode ser necessário autenticar no registro npm."
                        Write-Warning $message
                        $failures.Add($message)
                    }
                }
            }
        }
    }

    foreach ($pythonVersion in @('3.12', '3.14')) {
        $restoreThisVersion = ($pythonVersion -eq '3.12' -and $RestorePython312Packages) -or
                              ($pythonVersion -eq '3.14' -and $RestorePython314Packages)
        if (-not $restoreThisVersion) { continue }

        $category = "Pacote Python global (py $pythonVersion)"
        $pythonRows = @($inventory | Where-Object Categoria -eq $category)
        if ($pythonRows.Count -eq 0) {
            Write-Host "O inventário não contém pacotes para Python $pythonVersion."
            continue
        }
        $py = Get-Command py.exe -CommandType Application -ErrorAction SilentlyContinue
        if (-not $py) { $py = Get-Command py -ErrorAction SilentlyContinue }
        if (-not $py) {
            $message = "O Python Launcher não está no PATH. Instale Python $pythonVersion, abra um novo PowerShell e rode novamente com -SkipWinGetImport."
            Write-Warning $message
            $failures.Add($message)
            continue
        }

        $pythonSpecs = @()
        foreach ($row in $pythonRows) {
            if ($row.Nome -notmatch '^[A-Za-z0-9_.-]+$' -or $row.Versao -notmatch '^[A-Za-z0-9.+!-]+$') {
                Write-Warning "Pacote Python ignorado por formato inesperado: $($row.Nome)"
                continue
            }
            if ($UseLatestLanguagePackages) { $pythonSpecs += $row.Nome }
            else { $pythonSpecs += "$($row.Nome)==$($row.Versao)" }
        }
        if ($pythonSpecs.Count -eq 0) { continue }

        $probe = @(& $py.Source ("-$pythonVersion") '-m' 'pip' '--version' 2>&1)
        $probeExitCode = $LASTEXITCODE
        if ($probeExitCode -ne 0) {
            Write-Warning "Python $pythonVersion ou pip não está instalado. Instale essa versão e tente novamente."
            continue
        }

        $requirementsPath = Join-Path $env:TEMP ("pc-restore-python-{0}-{1}.txt" -f $pythonVersion.Replace('.', ''), [guid]::NewGuid().ToString('N'))
        if ($PSCmdlet.ShouldProcess(("Python ${pythonVersion}: " + ($pythonSpecs -join ', ')), 'pip install --user')) {
            try {
                $pythonSpecs | Set-Content -LiteralPath $requirementsPath -Encoding UTF8
                $pipArgs = @(("-$pythonVersion"), '-m', 'pip', 'install', '--user', '--disable-pip-version-check', '--requirement', $requirementsPath)
                $pipOutput = @(& $py.Source @pipArgs 2>&1)
                $pipExitCode = $LASTEXITCODE
                foreach ($line in $pipOutput) { Write-Host ([string]$line) }
                if ($pipExitCode -ne 0) {
                    $message = "pip para Python $pythonVersion terminou com código $pipExitCode. Veja o log."
                    Write-Warning $message
                    $failures.Add($message)
                }
            } finally {
                Remove-Item -LiteralPath $requirementsPath -Force -ErrorAction SilentlyContinue
            }
        }
    }

    if (Test-Path -LiteralPath $exceptionsPath) {
        $exceptionCount = @(Import-Csv -LiteralPath $exceptionsPath).Count
        Write-Host "Há $exceptionCount avisos/exceções do WinGet registrados em winget-itens-excecao.csv."
    }
    Write-Host 'Jogos, drivers específicos, licenças, logins e dados pessoais exigem as etapas descritas em README_RESTAURACAO.md.'
    Write-Host "Log desta execução: $logPath"
} catch {
    $message = $_.Exception.Message
    Write-Warning $message
    $failures.Add($message)
} finally {
    if ($transcriptStarted) { Stop-Transcript | Out-Null }
}

if ($failures.Count -gt 0) {
    Write-Warning ("A execução teve {0} etapa(s) que precisam de atenção:" -f $failures.Count)
    foreach ($failure in $failures) { Write-Warning "- $failure" }
    exit 1
}
