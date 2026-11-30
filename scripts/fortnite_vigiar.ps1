# Vigia leve do Fortnite durante o jogo (so leitura, sem WMI nem contadores). Espera o Fortnite abrir (ate -EsperaMin),
# e a cada -Intervalo s grava uma linha: engasgos novos do FortniteGame.log (HITCHHUNTER por tipo, o pior em ms), RAM livre
# (.NET) e os 3 processos de fora do jogo que mais usaram CPU. Para sozinho quando o Fortnite fecha.
# Cada linha vai direto para o arquivo (medicoes\fortnite_sessao_<data>.txt), entao nada se perde se algo fechar no meio.
# Atalho: Area de Trabalho\Vigiar Fortnite.cmd (abrir ANTES de jogar). Nao depende do Claude.
param([int]$Intervalo = 120, [int]$Minutos = 240, [int]$EsperaMin = 15, [string]$Arquivo = '')
$ErrorActionPreference = 'SilentlyContinue'
if (-not $Arquivo) { $Arquivo = "C:\OtimizacaoPC\medicoes\fortnite_sessao_$(Get-Date -Format yyyyMMdd_HHmm).txt" }
function Write-Linha([string]$t) { $t; Add-Content -Path $Arquivo -Value $t -Encoding UTF8 }
Add-Type -AssemblyName Microsoft.VisualBasic
$ci = New-Object Microsoft.VisualBasic.Devices.ComputerInfo
$log = "$env:LOCALAPPDATA\FortniteGame\Saved\Logs\FortniteGame.log"
Write-Linha "$(Get-Date -Format 'yyyy-MM-dd HH:mm') vigia iniciado; esperando o Fortnite (ate $EsperaMin min)"
$t0 = Get-Date
while (-not (Get-Process FortniteClient-Win64-Shipping)) {
    if (((Get-Date) - $t0).TotalMinutes -gt $EsperaMin) { Write-Linha "$(Get-Date -Format HH:mm) o Fortnite nao abriu: fim"; exit }
    Start-Sleep 10
}
Start-Sleep 20
$pos = if (Test-Path $log) { (Get-Item $log).Length } else { 0 }
Write-Linha "$(Get-Date -Format HH:mm) Fortnite aberto; medindo a cada $Intervalo s"
$fim = (Get-Date).AddMinutes($Minutos)
$cpuAntes = @{}; Get-Process | ForEach-Object { $cpuAntes[$_.Id] = $_.CPU }
$total = 0
while ((Get-Date) -lt $fim) {
    Start-Sleep $Intervalo
    $aberto = [bool](Get-Process FortniteClient-Win64-Shipping)
    $novo = ''
    if (Test-Path $log) {
        $len = (Get-Item $log).Length
        if ($len -lt $pos) { $pos = 0 }
        $fs = [IO.File]::Open($log, 'Open', 'Read', 'ReadWrite'); $fs.Seek($pos, 'Begin') | Out-Null
        $sr = New-Object IO.StreamReader($fs); $novo = $sr.ReadToEnd(); $sr.Close(); $pos = $len
    }
    $h = [regex]::Matches($novo, 'Hitch in (\w+) of ([\d.]+) ms'); $total += $h.Count
    $tipos = ($h | Group-Object { $_.Groups[1].Value } | ForEach-Object { '{0}:{1}' -f $_.Name, $_.Count }) -join ' '
    $pior = if ($h.Count) { ($h | ForEach-Object { [double]$_.Groups[2].Value } | Measure-Object -Maximum).Maximum } else { 0 }
    $top = Get-Process | Where-Object { $_.ProcessName -notmatch 'Fortnite|Idle|System' } | ForEach-Object {
        $d = $_.CPU - $cpuAntes[$_.Id]; [pscustomobject]@{N = $_.ProcessName; P = [math]::Round($d / $Intervalo / [Environment]::ProcessorCount * 100, 1) } } |
        Sort-Object P -Descending | Select-Object -First 3
    $cpuAntes = @{}; Get-Process | ForEach-Object { $cpuAntes[$_.Id] = $_.CPU }
    Write-Linha ('{0} engasgos {1} (pior {2:N0} ms) [{3}] | RAM livre {4:N1} GB | fora do jogo: {5}' -f (Get-Date -Format HH:mm), $h.Count, $pior, $tipos, ($ci.AvailablePhysicalMemory / 1GB), (($top | ForEach-Object { "$($_.N) $($_.P)%" }) -join ', '))
    if (-not $aberto) { Write-Linha "$(Get-Date -Format HH:mm) Fortnite fechado; total de engasgos na sessao: $total"; break }
}
