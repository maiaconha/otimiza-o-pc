# Abre uma sessao pela ponte (copia do save e das opcoes), entra no jogo no ponto do save, espera a compilacao de fundo,
# mede 2x40 s com a camera parada e copia os tempos de GPU por etapa (RX_VK_PASS_TIMING) se ligados.
# Uso: longshot_estatico.ps1 -Nome T2 [-Env 'RX_VK_PASS_TIMING=1','RX_VK_GCN_FALLBACK_NOOPT=0']
param([Parameter(Mandatory = $true)][string]$Nome, [string[]]$Env = @(), [string]$GameDir = "$env:USERPROFILE\Games\Longshot\stable\v3.2.0")
$ErrorActionPreference = 'Continue'
$T = "$env:LOCALAPPDATA\LongshotLauncher\toolchains\v3.2.0\LongshotBuilder\tools"; $py = "$T\python\python.exe"; $ctl = "$T\scripts\longshot_ctl.py"
$Base = 'C:\OtimizacaoPC\medicoes\longshot\runs'; $run = "$Base\$Nome"; $user = "$Base\${Nome}_user"; $log = "$run\log.txt"
function C { & $py -I $ctl --run $run @args 2>$null }
if (Get-Process longshot -ErrorAction SilentlyContinue) { 'FIM ERRO: jogo aberto'; exit 1 }
New-Item -ItemType Directory -Force $user | Out-Null; Copy-Item "$env:APPDATA\Longshot\longshot_options.ini" "$user\longshot_options.ini"
$envArgs = @(); foreach ($e in $Env) { $envArgs += '--env'; $envArgs += $e }
$t0 = Get-Date
& $py -I $ctl launch $GameDir --save "$env:APPDATA\Longshot\save\5a3c9e1f0b7d24680000000000000001" --user $user --run $run --ready bridge --timeout 300 @envArgs | Out-Null
while (((Get-Date) - $t0).TotalMinutes -lt 40) { $s = C status | Select-Object -First 1; if ($s -match 'state (menu|play)') { break }; if (-not (Get-Process longshot -ErrorAction SilentlyContinue)) { 'FIM ERRO: jogo fechou'; exit 2 }; Start-Sleep 20 }
"$Nome menu em $([int]((Get-Date)-$t0).TotalSeconds) s"
C wait present --frames 150 --timeout 90 | Out-Null
for ($i = 0; $i -lt 10; $i++) { $s = C status | Select-Object -First 1; if ($s -match 'state play') { break }; C press A --frames 6 | Out-Null; C wait in_play --timeout 60 | Out-Null; C wait present --frames 30 --timeout 20 | Out-Null }
$t1 = Get-Date; while (((Get-Date) - $t1).TotalMinutes -lt 8) { $a = (Get-Process longshot | Sort-Object WorkingSet64 -Descending | Select-Object -First 1).CPU; Start-Sleep 20; $z = (Get-Process longshot | Sort-Object WorkingSet64 -Descending | Select-Object -First 1).CPU; if ((($z - $a) / 20) -lt 1.6) { break } }
"$Nome no jogo e quieto em $([int]((Get-Date)-$t0).TotalSeconds) s: $(C status | Select-Object -Skip 1 -First 1)"
foreach ($k in 1, 2) {
    C wait present --frames 240 --timeout 60 | Out-Null; $n = (Get-Content $log).Count; C wait present --frames 1200 --timeout 120 | Out-Null; $t = Get-Content $log | Select-Object -Skip $n
    $fps = @($t | Select-String 'presents, ([\d.]+) fps; a frame: (\d+) draws' | ForEach-Object { [double]$_.Matches[0].Groups[1].Value }); $dr = @($t | Select-String 'presents, [\d.]+ fps; a frame: (\d+) draws \(\d+ skipped\), (\d+) dispatches' | ForEach-Object { '{0}/{1}' -f $_.Matches[0].Groups[1].Value, $_.Matches[0].Groups[2].Value }); $g = @($t | Select-String 'GPU time ([\d.]+) ms a frame' | ForEach-Object { [double]$_.Matches[0].Groups[1].Value })
    '{0} medida {1}: fps {2} (min {3})  gpu_ms {4}  draws/dispatches {5}' -f $Nome, $k, [math]::Round(($fps | Measure-Object -Average).Average, 1), ($fps | Measure-Object -Minimum).Minimum, $(if ($g.Count) { [math]::Round(($g | Measure-Object -Average).Average, 1) } else { '-' }), ($dr | Select-Object -Last 1)
}
$pt = Select-String -Path $log -Pattern 'GPU passes|pass(es)? tim|vk: gpu prof|gprof|fallback prog|spans' | Select-Object -Last 40
if ($pt) { $pt | ForEach-Object { $_.Line } | Out-File "$run\pass_timing.txt" -Encoding utf8; "pass timing: $($pt.Count) linhas em $run\pass_timing.txt" }
"faulted: $((Select-String -Path $log -Pattern 'driver faulted').Count); commit near: $((Select-String -Path $log -Pattern 'commit limit near').Count); compute >=1s: $((Select-String -Path $log -Pattern 'driver compiled it in').Count)"
C stop --timeout 60 | Select-String '"stop_method"'
'FIM OK'
