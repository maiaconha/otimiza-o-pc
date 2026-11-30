# Mede sensores com o HWiNFO por um tempo fixo. Nao altera configuracoes do sistema.
# O HWiNFO pede administrador e carrega o proprio driver so enquanto esta aberto. Intervalo de 2 s.
param(
    [string]$Rotulo = 'parado_ANTES',
    [int]$Segundos = 90
)
$raiz = 'C:\OtimizacaoPC'
$ts = Get-Date -Format 'yyyyMMdd_HHmmss'
Start-Transcript -Path "$raiz\logs\medir_temperatura_${Rotulo}_$ts.log" -Force | Out-Null
$ok = $true
try {
    $app = "$raiz\ferramentas\hwinfo\app"
    $exe = "$app\HWiNFO64.exe"
    if (-not (Test-Path $exe)) { throw "HWiNFO nao encontrado em $exe" }

    # Preferencias do proprio HWiNFO, na pasta dele: so sensores, sem buscar atualizacao, 2 s entre leituras.
    $ini = "$app\HWiNFO64.INI"
    if (-not (Test-Path $ini)) {
        $conteudo = @('[Settings]', 'SensorsOnly=1', 'ShowWelcomeAndProgress=0', 'OpenSystemSummary=0', 'OpenSensors=1', 'MinimalizeMainWnd=1', 'MinimalizeSensors=1', 'AutoUpdate=0', 'AutoUpdateBetaDisable=1', 'SensorInterval=2000')
        [IO.File]::WriteAllLines($ini, $conteudo)
        "Preferencias do HWiNFO criadas em $ini"
    }

    $csv = "$raiz\medicoes\hwinfo_${Rotulo}_$ts.csv"
    $argumentos = "-log_format=1 -max_time=$Segundos -l$csv"
    "Abrindo o HWiNFO: $argumentos"
    "Aguardando o Sim no UAC..."
    Start-Process -FilePath $exe -ArgumentList $argumentos -Verb RunAs -WorkingDirectory $app
    "UAC aprovado as $(Get-Date -Format 'HH:mm:ss')."

    $limite = (Get-Date).AddSeconds($Segundos + 60)
    Start-Sleep -Seconds 5
    while ((Get-Date) -lt $limite -and (Get-Process -Name 'HWiNFO64' -ErrorAction SilentlyContinue)) { Start-Sleep -Seconds 3 }

    if (Get-Process -Name 'HWiNFO64' -ErrorAction SilentlyContinue) { "AVISO: o HWiNFO continua aberto depois do prazo. Feche pelo icone perto do relogio." }
    else { "HWiNFO fechou sozinho as $(Get-Date -Format 'HH:mm:ss')." }

    if (Test-Path $csv) {
        "CSV: $csv ($([math]::Round((Get-Item $csv).Length / 1KB)) KB)"
        & powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$raiz\scripts\ler_hwinfo.ps1" -Arquivo $csv
    } else {
        $ok = $false
        "ERRO: o CSV nao foi criado. Pode haver uma janela do HWiNFO esperando resposta."
    }
} catch {
    $ok = $false
    "ERRO: $($_.Exception.Message)"
}
if ($ok) { "`nFIM OK" } else { "`nFIM ERRO" }
Stop-Transcript | Out-Null
