# Instala um app.asar do Greenlight gerado por greenlight_asar_patch.py (ou o original, para desfazer).
# Uso (como administrador, Greenlight fechado):
#   greenlight_instalar_asar.ps1 -Arquivo C:\OtimizacaoPC\backups\greenlight\app.asar.suave
#   greenlight_instalar_asar.ps1 -Arquivo C:\OtimizacaoPC\backups\greenlight\app.asar.original   (desfaz tudo)
param([Parameter(Mandatory)][string]$Arquivo)
$ts = Get-Date -Format 'yyyyMMdd_HHmmss'
Start-Transcript -Path "C:\OtimizacaoPC\logs\greenlight_instalar_asar_$ts.log" -Force | Out-Null
$destino = 'C:\Program Files\Greenlight\resources\app.asar'
try {
    if (Get-Process Greenlight -ErrorAction SilentlyContinue) { throw 'Feche o Greenlight antes.' }
    if (-not (Test-Path -LiteralPath $Arquivo)) { throw "Nao achei $Arquivo" }
    if (-not (Test-Path 'C:\OtimizacaoPC\backups\greenlight\app.asar.original')) { throw 'Sem backup do original; parei.' }
    Copy-Item -LiteralPath $Arquivo -Destination $destino -Force
    $a = (Get-FileHash -LiteralPath $Arquivo).Hash; $b = (Get-FileHash -LiteralPath $destino).Hash
    "Instalado: $Arquivo -> $destino | hash confere: $($a -eq $b)"
    if ($a -ne $b) { throw 'Hash diferente apos copiar' }
    "FIM OK"
} catch { "ERRO: $($_.Exception.Message)"; "FIM ERRO" } finally { Stop-Transcript | Out-Null }
