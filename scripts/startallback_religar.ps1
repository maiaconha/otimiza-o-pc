# Religa o StartAllBack (desfaz o "Disable program for current user"). Sem administrador (so HKCU).
# Uso: startallback_religar.ps1 [-Pasta C:\OtimizacaoPC\backups\startallback\<data>]
param([string]$Pasta = '')
$raiz = 'C:\OtimizacaoPC'
Start-Transcript -Path "$raiz\logs\startallback_religar_$(Get-Date -Format yyyyMMdd_HHmmss).log" -Force | Out-Null
$ok = $false
try {
    Remove-ItemProperty -Path 'HKCU:\Software\StartIsBack' -Name Disabled -ErrorAction SilentlyContinue
    if ($Pasta -and (Test-Path "$Pasta\StartIsBack_HKCU.reg")) {
        $ErrorActionPreference = 'Continue'
        & reg.exe import "$Pasta\StartIsBack_HKCU.reg" 2>$null | Out-Null
        if ($LASTEXITCODE -ne 0) { throw "reg import falhou ($LASTEXITCODE)" }
        "OK    configuracao restaurada de $Pasta"
    }
    "Reiniciando o Explorer..."
    Get-Process explorer -ErrorAction SilentlyContinue | Stop-Process -Force
    Start-Sleep -Seconds 3
    if (-not (Get-Process explorer -ErrorAction SilentlyContinue)) { Start-Process explorer.exe }
    Start-Sleep -Seconds 5
    $m = (Get-Process explorer | Select-Object -First 1).Modules | Where-Object { $_.ModuleName -match 'StartAllBack' } | ForEach-Object ModuleName
    "StartAllBack carregado no Explorer: " + $(if ($m) { $m -join ', ' } else { 'nao' })
    $ok = [bool]$m
} catch { "ERRO: $($_.Exception.Message)" }
if ($ok) { "`nFIM OK" } else { "`nFIM ERRO" }
Stop-Transcript | Out-Null
