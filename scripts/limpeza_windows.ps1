# Limpeza oficial do Windows: Limpeza de Disco (cleanmgr /sagerun) + DISM /StartComponentCleanup (sem /ResetBase).
# Precisa de administrador. Uso: limpeza_windows.ps1 [-DryRun]
# Fica de fora de proposito: cache de shaders (D3D), Lixeira, dumps de erro (diagnostico das quedas),
# Defender, arquivos ESD de reinstalacao, versoes de arquivos, pacotes de driver.
# Reversao: limpeza_windows_reverter.ps1 (restaura as marcas StateFlags0777; os arquivos limpos nao voltam, sao caches/restos).
param([switch]$DryRun)
$raiz = 'C:\OtimizacaoPC'
$ts = Get-Date -Format 'yyyyMMdd_HHmmss'
Start-Transcript -Path "$raiz\logs\limpeza_windows_$ts.log" -Force | Out-Null
$ok = $false
$vc = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\VolumeCaches'
$handlers = @(
    'Temporary Files', 'Update Cleanup', 'Delivery Optimization Files', 'Windows Error Reporting Files',
    'Thumbnail Cache', 'Temporary Setup Files', 'Old ChkDsk Files', 'Setup Log Files',
    'Windows Upgrade Log Files', 'Downloaded Program Files', 'Internet Cache Files',
    'Diagnostic Data Viewer database files', 'Feedback Hub Archive log files'
)
function Livre { [math]::Round((New-Object IO.DriveInfo 'C').AvailableFreeSpace / 1GB, 2) }
try {
    $adm = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    if (-not $adm) { throw 'precisa ser executado como administrador' }
    "Modo: " + $(if ($DryRun) { 'SIMULACAO (nada sera limpo)' } else { 'APLICAR' })
    $l0 = Livre; "C: livre antes: $l0 GB"

    # Backup das chaves que vou marcar
    $bk = "$raiz\backups\limpeza_windows\$ts"; New-Item -ItemType Directory -Force $bk | Out-Null
    $ErrorActionPreference = 'Continue'
    & reg.exe export 'HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\VolumeCaches' "$bk\VolumeCaches.reg" /y 2>$null | Out-Null
    if ($LASTEXITCODE -ne 0) { throw "reg export falhou ($LASTEXITCODE)" }
    $ErrorActionPreference = 'Stop'
    "Backup: $bk\VolumeCaches.reg"

    $existentes = $handlers | Where-Object { Test-Path "$vc\$_" }
    $faltando = $handlers | Where-Object { -not (Test-Path "$vc\$_") }
    "Categorias que serao limpas: " + ($existentes -join ', ')
    if ($faltando) { "Nao existem neste Windows (ignoradas): " + ($faltando -join ', ') }

    if (-not $DryRun) {
        "`n--- Ponto de restauracao ---"
        try { Checkpoint-Computer -Description "OtimizacaoPC limpeza $ts" -RestorePointType MODIFY_SETTINGS -ErrorAction Stop; "Ponto de restauracao criado." }
        catch { "AVISO: ponto de restauracao nao criado: $($_.Exception.Message)" }

        "`n--- Limpeza de Disco (cleanmgr /sagerun:777) ---"
        foreach ($h in $existentes) { Set-ItemProperty -Path "$vc\$h" -Name StateFlags0777 -Value 2 -Type DWord }
        $t0 = Get-Date
        $p = Start-Process cleanmgr.exe -ArgumentList '/sagerun:777' -PassThru -Wait
        "cleanmgr terminou em {0:N0} s (codigo {1})" -f ((Get-Date) - $t0).TotalSeconds, $p.ExitCode
        foreach ($h in $existentes) { Remove-ItemProperty -Path "$vc\$h" -Name StateFlags0777 -ErrorAction SilentlyContinue }
        "Marcas StateFlags0777 removidas (registro como antes)."
        $l1 = Livre; "C: livre depois do cleanmgr: $l1 GB (+{0:N2})" -f ($l1 - $l0)
    }

    "`n--- DISM: analise do repositorio de componentes ---"
    $ErrorActionPreference = 'Continue'
    $an = & dism.exe /Online /Cleanup-Image /AnalyzeComponentStore /English 2>&1 | Out-String
    $ErrorActionPreference = 'Stop'
    $an
    if (-not $DryRun) {
        if ($an -match 'Component Store Cleanup Recommended\s*:\s*Yes') {
            "--- DISM /StartComponentCleanup (sem /ResetBase) ---"
            $t0 = Get-Date
            $ErrorActionPreference = 'Continue'
            $cl = & dism.exe /Online /Cleanup-Image /StartComponentCleanup /English 2>&1 | Out-String
            $cod = $LASTEXITCODE
            $ErrorActionPreference = 'Stop'
            $cl
            "DISM terminou em {0:N0} s (codigo {1})" -f ((Get-Date) - $t0).TotalSeconds, $cod
        } else { "DISM nao recomenda limpeza (ou a analise falhou); pulado." }
    }
    $l2 = Livre
    "`nC: livre: antes $l0 GB -> agora $l2 GB (+{0:N2} GB)" -f ($l2 - $l0)
    $ok = $true
} catch { "ERRO: $($_.Exception.Message)" }
if ($ok) { "`nFIM OK" } else { "`nFIM ERRO" }
Stop-Transcript | Out-Null
