# Mede (so leitura) a taxa real recebida pela placa Ethernet enquanto o app do Xbox transmite.
# Uma amostra a cada 2 s (regra do CLAUDE.md). Sem administrador.
param([int]$Segundos = 180, [string]$Rotulo = 'app')
$raiz = 'C:\OtimizacaoPC'
$ts = Get-Date -Format 'yyyyMMdd_HHmmss'
Start-Transcript -Path "$raiz\logs\medir_stream_app_$ts.log" -Force | Out-Null
$ok = $false
try {
    $ctr = '\Network Interface(Realtek*)\Bytes Received/sec'
    $n = [int]($Segundos / 2)
    "Rotulo: $Rotulo | medindo $Segundos s ($n amostras de 2 s)..."
    $res = New-Object System.Collections.Generic.List[object]
    for ($i = 0; $i -lt $n; $i++) {
        $s = Get-Counter -Counter $ctr -SampleInterval 2 -MaxSamples 1 -ErrorAction Stop
        $bps = ($s.CounterSamples | Measure-Object -Property CookedValue -Sum).Sum
        $mbit = [math]::Round($bps * 8 / 1e6, 2)
        $res.Add([pscustomobject]@{ Hora = (Get-Date -Format 'HH:mm:ss'); Mbit = $mbit; XboxApp = [bool](Get-Process XboxPcApp -ErrorAction SilentlyContinue) })
    }
    $csv = "$raiz\medicoes\stream_app_${Rotulo}_$ts.csv"
    $res | Export-Csv $csv -NoTypeInformation -Encoding UTF8
    $v = $res | ForEach-Object Mbit
    $st = $v | Measure-Object -Average -Minimum -Maximum
    "=== Resultado ==="
    "Mbit/s media {0:N1} | min {1:N1} | max {2:N1}" -f $st.Average, $st.Minimum, $st.Maximum
    $ord = $v | Sort-Object
    "Mediana {0:N1} | 90% das amostras abaixo de {1:N1}" -f $ord[[int]($ord.Count/2)], $ord[[int]($ord.Count*0.9)]
    "Amostras acima de 8 Mbit/s: {0} de {1}" -f ($v | Where-Object { $_ -gt 8 }).Count, $v.Count
    "Linha do tempo (Mbit/s): " + ($v -join ' ')
    "CSV: $csv"
    $ok = $true
} catch { "ERRO: $($_.Exception.Message)" }
if ($ok) { "`nFIM OK" } else { "`nFIM ERRO" }
Stop-Transcript | Out-Null
