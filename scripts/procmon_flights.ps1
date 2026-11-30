# Somente leitura. Precisa de administrador (o Process Monitor carrega o driver de captura dele).
# Grava ~50 s de atividade com o Process Monitor (Sysinternals, assinado pela Microsoft), enquanto:
#  - roda scripts\consulta_flights.ps1 (pede TriggeredFlightIds ao Windows);
#  - o Claude abre o app Xbox (o XboxPcAppFT monta o cabecalho x-ms-ostriggeredflightids).
# Depois filtra so registro/arquivos desses processos e grava CSV pequeno em logs\procmon_<data>\.
param([int]$Segundos = 50)
$raiz = 'C:\OtimizacaoPC'
$ts = Get-Date -Format 'yyyyMMdd_HHmmss'
Start-Transcript -Path "$raiz\logs\procmon_flights_$ts.log" -Force | Out-Null
$ok = $false
$pm = "$raiz\ferramentas\procmon\Procmon64.exe"
$dir = "$raiz\logs\procmon_$ts"
try {
    if ((Get-AuthenticodeSignature $pm).Status -ne 'Valid') { throw 'Assinatura do Procmon64.exe invalida.' }
    New-Item -ItemType Directory -Force -Path $dir | Out-Null
    $pml = "$dir\captura.pml"
    Start-Process $pm -ArgumentList "/AcceptEula /Quiet /Minimized /BackingFile `"$pml`""
    Start-Sleep -Seconds 6
    "pronto $(Get-Date -Format HH:mm:ss)" | Out-File "$raiz\logs\procmon_pronto.txt" -Encoding utf8
    "Captura iniciada. Rodando a consulta..."
    $q = Start-Process powershell.exe -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$raiz\scripts\consulta_flights.ps1`" -Saida `"$dir\consulta.txt`"" -PassThru -WindowStyle Hidden
    $q.WaitForExit(40000) | Out-Null
    "Consulta PID $($q.Id) terminou. Esperando o app Xbox (resto de $Segundos s)..."
    Start-Sleep -Seconds $Segundos
    & $pm /Terminate
    Start-Sleep -Seconds 5
    "Convertendo para CSV..."
    $csv = "$dir\captura.csv"
    $c = Start-Process $pm -ArgumentList "/AcceptEula /Quiet /OpenLog `"$pml`" /SaveAs `"$csv`"" -PassThru
    $c.WaitForExit(300000) | Out-Null
    if (-not (Test-Path $csv)) { throw 'CSV nao foi gerado.' }
    "CSV total: $([int]((Get-Item $csv).Length/1MB)) MB"
    $rows = Import-Csv $csv
    $alvo = $rows | Where-Object { ($_.'Process Name' -match '^XboxPcApp' -or ($_.'Process Name' -eq 'powershell.exe' -and $_.PID -eq [string]$q.Id)) -and $_.Operation -match '^(Reg|CreateFile|QueryOpen|ReadFile)' }
    $alvo | Export-Csv "$dir\filtrado.csv" -NoTypeInformation -Encoding UTF8
    "Linhas filtradas: $(@($alvo).Count) (de $(@($rows).Count))"
    & icacls.exe $dir /grant "*S-1-5-32-545:(OI)(CI)R" /T 2>$null | Out-Null
    $ok = $true
} catch { "ERRO: $($_.Exception.Message)" }
Remove-Item "$raiz\logs\procmon_pronto.txt" -ErrorAction SilentlyContinue
if ($ok) { "`nFIM OK" } else { "`nFIM ERRO" }
Stop-Transcript | Out-Null
