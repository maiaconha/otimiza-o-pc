# Reverte o registro da limpeza_windows.ps1: remove qualquer StateFlags0777 que tenha ficado e reimporta o backup.
# Os arquivos limpos (caches e restos de atualizacao) nao voltam. Precisa de administrador.
param([string]$Pasta = '')
$raiz = 'C:\OtimizacaoPC'
Start-Transcript -Path "$raiz\logs\limpeza_windows_reverter_$(Get-Date -Format yyyyMMdd_HHmmss).log" -Force | Out-Null
$ok = $false
try {
    $vc = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\VolumeCaches'
    Get-ChildItem $vc | ForEach-Object { Remove-ItemProperty -Path $_.PSPath -Name StateFlags0777 -ErrorAction SilentlyContinue }
    "StateFlags0777 removidas."
    if (-not $Pasta) { $Pasta = (Get-ChildItem "$raiz\backups\limpeza_windows" -Directory | Sort-Object Name | Select-Object -Last 1).FullName }
    if ($Pasta -and (Test-Path "$Pasta\VolumeCaches.reg")) {
        $ErrorActionPreference = 'Continue'
        & reg.exe import "$Pasta\VolumeCaches.reg" 2>$null | Out-Null
        if ($LASTEXITCODE -ne 0) { throw "reg import falhou ($LASTEXITCODE)" }
        "Backup reimportado de $Pasta"
    }
    $ok = $true
} catch { "ERRO: $($_.Exception.Message)" }
if ($ok) { "`nFIM OK" } else { "`nFIM ERRO" }
Stop-Transcript | Out-Null
