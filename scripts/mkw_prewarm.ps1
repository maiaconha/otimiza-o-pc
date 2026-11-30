# Pre-compila os shaders do MKW recomp com o modo proprio do jogo (mkw.exe --prewarm: compila, salva o cache e fecha, sem abrir o jogo).
# Tira o aviso pipeline-keys.prewarm (copia em backups\), roda, confere 'cache saved' no log e devolve o aviso.
# Uso: mkw_prewarm.ps1 [-GameDir C:\Games\mkw-0.1.18-teste] [-Minutos 20]
param([string]$GameDir = 'C:\Games\mkw-0.1.18-teste', [int]$Minutos = 20)
$ErrorActionPreference = 'Continue'
Start-Transcript -Path "C:\OtimizacaoPC\logs\mkw_prewarm_$(Get-Date -Format yyyyMMdd_HHmmss).log" | Out-Null
$outros = Get-Process -ErrorAction SilentlyContinue | Where-Object { $_.ProcessName -match '^(mkw|FortniteClient|longshot|Triforce|RobloxPlayer|javaw)|Win64-Shipping' }
if ($outros) { 'FIM ERRO: jogo aberto: ' + (($outros.ProcessName | Sort-Object -Unique) -join ', '); Stop-Transcript | Out-Null; exit 1 }
$marker = "$GameDir\pipeline-keys.prewarm"; $cache = "$GameDir\pipeline-cache.bin"; $logFile = "$GameDir\logs\mkw.log"
$bk = "C:\OtimizacaoPC\backups\mkw_prewarm_$(Get-Date -Format yyyyMMdd_HHmmss)"; New-Item -ItemType Directory -Force $bk | Out-Null
Copy-Item $cache "$bk\pipeline-cache.bin"; if (Test-Path $marker) { Copy-Item $marker "$bk\pipeline-keys.prewarm"; Remove-Item $marker }
'antes: cache {0:N1} MB; backup em {1}' -f ((Get-Item $cache).Length / 1MB), $bk
$t0 = Get-Date; $env:MKW_START_SCREEN = '0'
$proc = Start-Process -FilePath "$GameDir\mkw.exe" -ArgumentList '--prewarm' -WorkingDirectory $GameDir -PassThru
$peakGB = 0.0; $minCommitFreeGB = 999.0
while (-not $proc.HasExited -and ((Get-Date) - $t0).TotalMinutes -lt $Minutos) {
    Start-Sleep 5
    $all = Get-Process mkw -ErrorAction SilentlyContinue; if ($all) { $peakGB = [math]::Max($peakGB, (($all | Measure-Object PrivateMemorySize64 -Sum).Sum) / 1GB) }
    $osInfo = Get-CimInstance Win32_OperatingSystem; $minCommitFreeGB = [math]::Min($minCommitFreeGB, $osInfo.FreeVirtualMemory / 1MB)
}
if (-not $proc.HasExited) { "passou de $Minutos min: encerrando"; Stop-Process -Id $proc.Id -Force }
'tempo {0:N0} s; codigo {1}; memoria privada pico {2:N1} GB; memoria comprometida livre minima {3:N1} GB' -f ((Get-Date) - $t0).TotalSeconds, $proc.ExitCode, $peakGB, $minCommitFreeGB
$lines = Get-Content $logFile -ErrorAction SilentlyContinue
$lines | Select-String 'prewarm|cache saved|FATAL|out of memory' | Select-Object -Last 12 | ForEach-Object { $_.Line.Substring(0, [math]::Min(220, $_.Line.Length)) }
Copy-Item $logFile "C:\OtimizacaoPC\medicoes\mkw\prewarm_$(Split-Path $GameDir -Leaf).log" -Force -ErrorAction SilentlyContinue
'depois: cache {0:N1} MB' -f ((Get-Item $cache).Length / 1MB)
if (Test-Path "$bk\pipeline-keys.prewarm") { Copy-Item "$bk\pipeline-keys.prewarm" $marker -Force; 'aviso devolvido' }
# --prewarm nao escreve no logs\mkw.log (28/11: o 'cache saved' achado era de um log antigo). Sucesso = processo terminou sozinho e o cache cresceu.
$cresceu = (Get-Item $cache).LastWriteTime -gt $t0
if ($proc.ExitCode -eq 0 -and $cresceu) { 'FIM OK' } else { "FIM ERRO: nao terminou ou nao salvou (codigo $($proc.ExitCode), cache novo: $cresceu)" }
Stop-Transcript | Out-Null
