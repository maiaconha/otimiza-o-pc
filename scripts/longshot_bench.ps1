# Benchmark curto e repetivel numa sessao aberta pela ponte (longshot_ctl.py launch --run <pasta>).
# Gira a camera e anda sempre do mesmo jeito (~40 s) e resume o log so desse trecho. So leitura do jogo (entrada pela ponte oficial).
# Uso: powershell -NoProfile -ExecutionPolicy Bypass -File longshot_bench.ps1 -Run <pasta da sessao> -Rotulo F2
param([Parameter(Mandatory = $true)][string]$Run, [string]$Rotulo = '', [switch]$SoCamera)   # -SoCamera: so gira a camera (posicao fixa)
$ErrorActionPreference = 'Continue'
$T = "$env:LOCALAPPDATA\LongshotLauncher\toolchains\v3.2.0\LongshotBuilder\tools"
$py = "$T\python\python.exe"; $ctl = "$T\scripts\longshot_ctl.py"
$log = Join-Path $Run 'log.txt'
function Ctl { & $py -I $ctl --run $Run @args 2>$null }
$antes = (Get-Content $log).Count
$t0 = Get-Date
if ($SoCamera) {
    Ctl stick R 1 0 --frames 450 | Out-Null
    Ctl stick R -1 0 --frames 450 | Out-Null
} else {
    Ctl stick R 1 0 --frames 300 | Out-Null
    Ctl stick L 0 1 --frames 120 | Out-Null
    Ctl stick R -1 0 --frames 300 | Out-Null
    Ctl stick L 0 -1 --frames 120 | Out-Null
}
Ctl wait present --frames 240 --timeout 60 | Out-Null
$seg = [math]::Round(((Get-Date) - $t0).TotalSeconds)
$t = Get-Content $log | Select-Object -Skip $antes
$fps = @($t | Select-String -Pattern 'presents, ([\d.]+) fps; a frame' | ForEach-Object { [double]$_.Matches[0].Groups[1].Value })
$gpu = @($t | Select-String -Pattern 'GPU time ([\d.]+) ms a frame' | ForEach-Object { [double]$_.Matches[0].Groups[1].Value })
$heap = ($t | Select-String -Pattern 'heap 0 \(device\)[^;]*; used (\d+) of (\d+) MB' | Select-Object -Last 1)
$slow = @($t | Select-String -Pattern 'slow submit: ([\d.]+) ms' | ForEach-Object { [double]$_.Matches[0].Groups[1].Value })
$os = Get-CimInstance Win32_OperatingSystem
function Stat($a) { if (-not $a.Count) { return '-' }; $s = $a | Sort-Object; '{0} (min {1}, max {2})' -f [math]::Round(($a | Measure-Object -Average).Average, 1), $s[0], $s[-1] }
"rotulo         $Rotulo"
"duracao_s      $seg"
"fps_janelas    $($fps.Count): $(Stat $fps)"
"gpu_ms         $($gpu.Count): $(Stat $gpu)"
"vram_device    $(if($heap){ $heap.Matches[0].Groups[1].Value + ' de ' + $heap.Matches[0].Groups[2].Value + ' MB' } else { '-' })"
"submits_lentos $($slow.Count) (maior $(if($slow.Count){ ($slow | Measure-Object -Maximum).Maximum } else { 0 }) ms)"
"ram_livre_gb   $([math]::Round($os.FreePhysicalMemory/1MB,1))"
'FIM OK'
