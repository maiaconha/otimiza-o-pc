# Mede a qualidade real do Cloud Gaming no Edge. Somente leitura, sem administrador.
# Espera o streaming comecar (rede acima de 3 Mbit/s por 3 amostras seguidas), depois mede por -Segundos,
# uma amostra a cada 2 s: Mbit/s recebidos na placa de rede e uso do decodificador de video da GPU pelo Edge.
# Faixas de referencia da Microsoft (GB por hora -> Mbit/s): 720p 3 (~6,7), 720p alta 5 (~11), 1080p 7 (~15,6),
# 1080p alta 9 (~20), 1440p maxima 14 (~31).
# Uso: medir_stream_edge.ps1 -Rotulo ANTES [-Segundos 60] [-EsperaMax 600]
param([string]$Rotulo = 'TESTE', [int]$Segundos = 60, [int]$EsperaMax = 600)
$raiz = 'C:\OtimizacaoPC'
$ts = Get-Date -Format 'yyyyMMdd_HHmmss'
Start-Transcript -Path "$raiz\logs\medir_stream_edge_${Rotulo}_$ts.log" -Force | Out-Null
$ok = $false
function Rx { ((Get-Counter '\Network Interface(*)\Bytes Received/sec' -ErrorAction SilentlyContinue).CounterSamples | Measure-Object CookedValue -Sum).Sum * 8 / 1e6 }
function Dec {
    $ids = @(Get-Process msedge -ErrorAction SilentlyContinue | ForEach-Object Id)
    $s = (Get-Counter '\GPU Engine(*engtype_VideoDecode)\Utilization Percentage' -ErrorAction SilentlyContinue).CounterSamples
    ($s | Where-Object { $p = [regex]::Match($_.InstanceName, 'pid_(\d+)_').Groups[1].Value; $ids -contains [int]$p } | Measure-Object CookedValue -Sum).Sum
}
try {
    "Rotulo: $Rotulo | esperando o streaming comecar (ate $EsperaMax s)..."
    $seq = 0; $t0 = Get-Date
    while ($seq -lt 3) {
        if (((Get-Date) - $t0).TotalSeconds -gt $EsperaMax) { throw "Streaming nao detectado em $EsperaMax s." }
        Start-Sleep -Seconds 2
        # So conta como streaming se o Edge estiver decodificando video (evita confundir com downloads).
        if ((Rx) -gt 3 -and (Dec) -gt 1) { $seq++ } else { $seq = 0 }
    }
    "Streaming detectado as $(Get-Date -Format HH:mm:ss). Medindo $Segundos s..."
    $amostras = New-Object System.Collections.Generic.List[object]
    $fim = (Get-Date).AddSeconds($Segundos)
    while ((Get-Date) -lt $fim) {
        $amostras.Add([pscustomobject]@{ Hora = (Get-Date -Format HH:mm:ss); Mbps = [math]::Round((Rx), 2); Decod = [math]::Round((Dec), 1) })
        Start-Sleep -Seconds 2
    }
    $semVideo = @($amostras | Where-Object { $_.Decod -le 0 }).Count
    if ($semVideo -gt 0) { "Aviso: $semVideo amostra(s) sem o Edge decodificando video (jogo fora da tela ou pausado)." }
    $m = $amostras | Measure-Object Mbps -Average -Minimum -Maximum
    $d = $amostras | Measure-Object Decod -Average
    $abaixo = @($amostras | Where-Object { $_.Mbps -lt 6.7 }).Count
    $faixa = if ($m.Average -ge 28) { '1440p maxima' } elseif ($m.Average -ge 18) { '1080p alta qualidade' } elseif ($m.Average -ge 13) { '1080p' } elseif ($m.Average -ge 9) { '720p alta qualidade' } elseif ($m.Average -ge 5) { '720p' } else { 'abaixo de 720p' }
    '=== Resultado ==='
    "Amostras: $($amostras.Count) | Mbit/s media {0:N1} | min {1:N1} | max {2:N1}" -f $m.Average, $m.Minimum, $m.Maximum
    "Amostras abaixo de 6,7 Mbit/s (nivel de 720p): $abaixo de $($amostras.Count)"
    "Decodificador de video da GPU (Edge): media {0:N1}%" -f $d.Average
    "Faixa estimada pela taxa media: $faixa"
    $amostras | Export-Csv "$raiz\medicoes\stream_edge_${Rotulo}_$ts.csv" -NoTypeInformation -Encoding UTF8
    "CSV: medicoes\stream_edge_${Rotulo}_$ts.csv"
    $ok = $true
} catch { "ERRO: $($_.Exception.Message)" }
if ($ok) { "`nFIM OK" } else { "`nFIM ERRO" }
Stop-Transcript | Out-Null
