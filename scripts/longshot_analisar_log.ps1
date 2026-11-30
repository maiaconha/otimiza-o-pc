# Resume um longshot_log.txt (so leitura). Uso:
#   powershell -NoProfile -ExecutionPolicy Bypass -File longshot_analisar_log.ps1 [-Log <arquivo>] [-Rotulo E1]
# Sem -Log: usa o log atual do Longshot v3.2.0.
param(
    [string]$Log = "$env:USERPROFILE\Games\Longshot\stable\v3.2.0\logs\longshot_log.txt",
    [string]$Rotulo = ''
)
$ErrorActionPreference = 'Stop'
if (-not (Test-Path $Log)) { Write-Output "FIM ERRO: log nao encontrado: $Log"; exit 1 }

function Pct($arr, $p) { if (-not $arr -or $arr.Count -eq 0) { return $null }; $s = $arr | Sort-Object; return $s[[Math]::Min($s.Count - 1, [int]($s.Count * $p))] }

$t = Get-Content -LiteralPath $Log
$out = [ordered]@{ rotulo = $Rotulo; log = $Log; linhas = $t.Count }

# versao, driver, chaves ligadas
$out.versao   = ($t | Select-String -Pattern '^\[hos host\] longshot (v\S+)' | Select-Object -First 1).Matches.Groups[1].Value
$out.driver   = ($t | Select-String -Pattern 'vk: driver: (.+)$' | Select-Object -First 1).Matches.Groups[1].Value
$out.chaves   = ($t | Select-String -Pattern 'vk: policy: switches \(.+?\): (.+)$' | Select-Object -First 1).Matches.Groups[1].Value
$out.env_file = @($t | Select-String -Pattern 'longshot_env|env file' | Select-Object -First 3 | ForEach-Object { $_.Line })
$out.shared_warp = @($t | Select-String -Pattern "mesh fallback's warps in workgroup memory|shared warp's check|mesh_shared_warp=" | Select-Object -Last 3 | ForEach-Object { $_.Line })

# FPS (uma linha a cada 120 presents); ignora carregamentos (< 1 fps)
$fps = @($t | Select-String -Pattern 'presents, ([\d.]+) fps; a frame' | ForEach-Object { [double]$_.Matches[0].Groups[1].Value } | Where-Object { $_ -ge 1 })
$out.fps_amostras = $fps.Count
if ($fps.Count) {
    $out.fps_media   = [Math]::Round(($fps | Measure-Object -Average).Average, 1)
    $out.fps_p5      = Pct $fps 0.05
    $out.fps_p25     = Pct $fps 0.25
    $out.fps_mediana = Pct $fps 0.5
    $out.fps_abaixo_25 = @($fps | Where-Object { $_ -lt 25 }).Count
    $out.fps_abaixo_20 = @($fps | Where-Object { $_ -lt 20 }).Count
}

# Tempo de GPU por quadro
$gpu = @($t | Select-String -Pattern 'vk: GPU time ([\d.]+) ms a frame' | ForEach-Object { [double]$_.Matches[0].Groups[1].Value } | Where-Object { $_ -gt 5 })
if ($gpu.Count) { $out.gpu_ms_mediana = Pct $gpu 0.5; $out.gpu_ms_p95 = Pct $gpu 0.95 }

# Shaders que o driver nao conseguiu montar (draws pulados = geometria faltando)
$out.driver_faults = @($t | Select-String -Pattern 'driver faulted compiling').Count
$out.fallback_nao_feito = @($t | Select-String -Pattern 'compute pipeline of (\w+) .* could not be made' | ForEach-Object { $_.Matches[0].Groups[1].Value })
$lento = @($t | Select-String -Pattern 'compute pipelines: the driver is compiling (\d+), (\d+) of them for 30 s' | ForEach-Object { [int]$_.Matches[0].Groups[2].Value })
$out.compiles_lentos_max_simultaneos = if ($lento.Count) { ($lento | Measure-Object -Maximum).Maximum } else { 0 }
$secs = @($t | Select-String -Pattern 'compute pipelines: the driver is compiling' | ForEach-Object { [regex]::Matches($_.Line, '[0-9a-f]{16} (\d+) s') | ForEach-Object { [int]$_.Groups[1].Value } })
$out.compile_mais_longo_s = if ($secs.Count) { ($secs | Measure-Object -Maximum).Maximum } else { 0 }
$out.draws_pulados_compilando = @($t | Select-String -Pattern 'still compiling').Count

# Ultima linha de quadro (pipelines, texturas, VRAM das texturas)
$out.ultima_linha_quadro = ($t | Select-String -Pattern 'presents, [\d.]+ fps; a frame' | Select-Object -Last 1).Line

# Tempos por passe (so com RX_VK_PASS_TIMING)
$out.pass_timing = @($t | Select-String -Pattern 'vk: pass(es)? tim|GPU passes' | Select-Object -Last 3 | ForEach-Object { $_.Line })

$out.GetEnumerator() | ForEach-Object {
    $v = $_.Value; if ($v -is [array]) { $v = ($v -join ' | ') }
    '{0,-34} {1}' -f $_.Key, $v
}
Write-Output 'FIM OK'
