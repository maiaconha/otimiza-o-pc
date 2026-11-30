# Desfaz xbox_cloud_corrigir.ps1. Precisa de administrador.
# Uso: xbox_cloud_reverter.ps1 -Pasta C:\OtimizacaoPC\backups\xbox_cloud\<data>
# Volta a chave W32Time do registro e o tipo de inicio de W32Time, XblAuthManager, XblGameSave e XboxNetApiSvc.
# O relogio ja acertado nao e desfeito (a hora certa nao tem lado ruim).
param([Parameter(Mandatory = $true)][string]$Pasta, [switch]$DryRun)

$ErrorActionPreference = 'Stop'
$raiz = 'C:\OtimizacaoPC'
$ts = Get-Date -Format 'yyyyMMdd_HHmmss'
Start-Transcript -Path "$raiz\logs\xbox_cloud_reverter_$ts.log" -Force | Out-Null
$ok = $false
$mapa = @{ 'Auto' = 'Automatic'; 'Manual' = 'Manual'; 'Disabled' = 'Disabled' }
try {
    $json = Join-Path $Pasta 'estado_antes.json'
    $reg = Join-Path $Pasta 'W32Time.reg'
    if (-not (Test-Path $json) -or -not (Test-Path $reg)) { throw "Backup incompleto em $Pasta" }
    $antes = Get-Content $json -Raw | ConvertFrom-Json
    foreach ($s in $antes.Servicos) {
        if ($s.Nome -notin 'W32Time', 'XblAuthManager', 'XblGameSave', 'XboxNetApiSvc') { continue }
        $tipo = $mapa[[string]$s.Inicio]
        if ($DryRun) { "[DRYRUN] $($s.Nome): inicio $tipo"; continue }
        if ($tipo -eq 'Disabled') { Stop-Service -Name $s.Nome -Force -ErrorAction SilentlyContinue }
        Set-Service -Name $s.Nome -StartupType $tipo
        "OK    $($s.Nome): inicio $tipo"
    }
    if ($DryRun) { "[DRYRUN] reg import $reg" } else {
        # reg.exe escreve a mensagem de sucesso no stderr; no PowerShell 5.1 com Stop isso vira erro. Conferir pelo codigo de saida.
        $ErrorActionPreference = 'Continue'
        & reg.exe import $reg 2>$null | Out-Null
        $rc = $LASTEXITCODE
        $ErrorActionPreference = 'Stop'
        if ($rc -ne 0) { throw "reg import falhou (codigo $rc)" }
        "OK    registro W32Time restaurado de $reg"
    }
    $ok = $true
} catch { "ERRO: $($_.Exception.Message)" }
if ($ok) { "`nFIM OK" } else { "`nFIM ERRO" }
Stop-Transcript | Out-Null
