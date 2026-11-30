# Desfaz xbox_cloud_diagtrack.ps1. Precisa de administrador.
# Uso: xbox_cloud_diagtrack_reverter.ps1 -Pasta C:\OtimizacaoPC\backups\xbox_cloud_diagtrack\<data>
param([Parameter(Mandatory = $true)][string]$Pasta)
$ErrorActionPreference = 'Stop'
$raiz = 'C:\OtimizacaoPC'
Start-Transcript -Path "$raiz\logs\xbox_cloud_diagtrack_reverter_$(Get-Date -Format yyyyMMdd_HHmmss).log" -Force | Out-Null
$ok = $false
try {
    $antes = Get-Content (Join-Path $Pasta 'estado_antes.json') -Raw | ConvertFrom-Json
    $tipo = @{ 'Auto' = 'Automatic'; 'Manual' = 'Manual'; 'Disabled' = 'Disabled' }[[string]$antes.StartMode]
    if ($tipo -eq 'Disabled') { Stop-Service -Name DiagTrack -Force -ErrorAction SilentlyContinue }
    Set-Service -Name DiagTrack -StartupType $tipo
    # reg.exe escreve a mensagem de sucesso no stderr; no PowerShell 5.1 com Stop isso vira erro. Conferir pelo codigo de saida.
    $ErrorActionPreference = 'Continue'
    & reg.exe import (Join-Path $Pasta 'DiagTrack.reg') 2>$null | Out-Null
    $rc = $LASTEXITCODE
    $ErrorActionPreference = 'Stop'
    if ($rc -ne 0) { throw "reg import falhou (codigo $rc)" }
    "OK    DiagTrack: inicio $tipo; registro restaurado"
    $ok = $true
} catch { "ERRO: $($_.Exception.Message)" }
if ($ok) { "`nFIM OK" } else { "`nFIM ERRO" }
Stop-Transcript | Out-Null
