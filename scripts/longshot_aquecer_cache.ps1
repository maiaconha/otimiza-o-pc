# Aquece o cache de shaders do driver AMD numa sessao da ponte (W1), fecha direito, reabre (W2) e mede se o cache foi reaproveitado.
# So usa a ponte oficial (longshot_ctl.py) e copias do save/opcoes. Uso:
#   powershell -NoProfile -ExecutionPolicy Bypass -File longshot_aquecer_cache.ps1
param([string]$R = 'C:\OtimizacaoPC\medicoes\longshot\runs')
$ErrorActionPreference = 'Continue'
$T = "$env:LOCALAPPDATA\LongshotLauncher\toolchains\v3.2.0\LongshotBuilder\tools"
$py = "$T\python\python.exe"; $ctl = "$T\scripts\longshot_ctl.py"
$G = "$env:USERPROFILE\Games\Longshot\stable\v3.2.0"
$save = "$env:APPDATA\Longshot\save\5a3c9e1f0b7d24680000000000000001"
$bench = 'C:\OtimizacaoPC\scripts\longshot_bench.ps1'
function Ctl($run) { & $py -I $ctl --run $run @args 2>$null }
function Log($m) { "$(Get-Date -Format HH:mm:ss) $m" }
function GameCpu { $p = Get-Process longshot -ErrorAction SilentlyContinue | Sort-Object WorkingSet64 -Descending | Select-Object -First 1; if ($p) { $p.CPU } else { $null } }
function EsperaMenu($run, $min) {
    $t0 = Get-Date
    while (((Get-Date) - $t0).TotalMinutes -lt $min) {
        $s = Ctl $run status | Select-Object -First 1
        if ($s -match 'state (menu|play)') { return $true }
        if (-not (Get-Process longshot -ErrorAction SilentlyContinue)) { return $false }
        Start-Sleep 20
    }
    return $false
}
function EsperaQuieto($min) {   # CPU do jogo < 1,5 nucleo por 60 s seguidos
    $t0 = Get-Date; $quieto = 0
    while (((Get-Date) - $t0).TotalMinutes -lt $min) {
        $a = GameCpu; Start-Sleep 20; $b = GameCpu
        if ($null -eq $a -or $null -eq $b) { return }
        $nucleos = ($b - $a) / 20
        if ($nucleos -lt 1.5) { $quieto += 20 } else { $quieto = 0 }
        if ($quieto -ge 60) { Log "jogo quieto (CPU $([math]::Round($nucleos,2)) nucleo)"; return }
    }
    Log "tempo esgotado esperando a CPU baixar"
}
function EntraNoJogo($run) {
    Ctl $run wait present --frames 150 --timeout 90 | Out-Null
    for ($i = 0; $i -lt 10; $i++) {
        $s = Ctl $run status | Select-Object -First 1
        if ($s -match 'state play') { break }
        Ctl $run press A --frames 6 | Out-Null
        Ctl $run wait in_play --timeout 60 | Out-Null; Ctl $run wait present --frames 30 --timeout 20 | Out-Null
    }
    Ctl $run wait present --frames 300 --timeout 150 | Out-Null
}
function Resumo($run) {
    $l = Join-Path $run 'log.txt'
    Select-String -Path $l -Pattern "driver shader cache at the start|driver's shader cache has|precompile: .* built into the pipeline cache .* in [\d.]+ s|nothing finished for" |
        Select-Object -First 4 | ForEach-Object { '   ' + $_.Line.Substring(0, [Math]::Min(200, $_.Line.Length)) }
}

# ---- W1: aquecimento
$run = "$R\W1"; if ($env:AQ_RUN1) { $run = $env:AQ_RUN1 }
Log "W1: esperando o menu"
if (-not (EsperaMenu $run 60)) { Log 'W1: jogo fechou ou nao chegou ao menu'; Write-Output 'FIM ERRO'; exit 1 }
Log 'W1: no menu; esperando o driver terminar de compilar'
EsperaQuieto 40
EntraNoJogo $run
Log "W1: em jogo: $(Ctl $run status | Select-Object -First 1)"
& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $bench -Run $run -Rotulo 'W1 passada 1' | Select-String 'fps_janelas|gpu_ms'
& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $bench -Run $run -Rotulo 'W1 passada 2' | Select-String 'fps_janelas|gpu_ms'
EsperaQuieto 15
Resumo $run
Ctl $run stop --timeout 60 | Select-String '"stop_method"|"exit_code"'
Start-Sleep 10
$f = Get-ChildItem "$env:LOCALAPPDATA\AMD\VkCache" -File -ErrorAction SilentlyContinue
Log "VkCache depois do W1: $($f.Count) arquivos, $([math]::Round(($f | Measure-Object Length -Sum).Sum/1MB)) MB"

# ---- W2: reabertura
$run2 = "$R\W2"; $user2 = "$R\W2_user"; if ($env:AQ_RUN2) { $run2 = $env:AQ_RUN2; $user2 = "${run2}_user" }; New-Item -ItemType Directory -Force $user2 | Out-Null
Copy-Item "$env:APPDATA\Longshot\longshot_options.ini" "$user2\longshot_options.ini"
$t0 = Get-Date
& $py -I $ctl launch $G --save $save --user $user2 --run $run2 --ready bridge --timeout 300 | Out-Null
if (-not (EsperaMenu $run2 60)) { Log 'W2: nao chegou ao menu'; Write-Output 'FIM ERRO'; exit 1 }
Log "W2: menu em $([math]::Round(((Get-Date)-$t0).TotalSeconds)) s desde a abertura"
Resumo $run2
EntraNoJogo $run2
& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $bench -Run $run2 -Rotulo 'W2 (cache quente?)' | Select-String 'rotulo|fps_janelas|gpu_ms|submits|ram'
$l2 = Join-Path $run2 'log.txt'
"   travadas >100 ms no W2: $(@(Select-String -Path $l2 -Pattern 'slow submit: (\d+)' | Where-Object { [int]$_.Matches[0].Groups[1].Value -gt 100 }).Count); driver faulted: $((Select-String -Path $l2 -Pattern 'driver faulted').Count)"
Ctl $run2 stop --timeout 60 | Select-String '"stop_method"'
Write-Output 'FIM OK'
