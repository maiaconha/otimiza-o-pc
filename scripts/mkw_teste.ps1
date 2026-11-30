# Teste automatico do MKW recomp (copia do SSD): corrida rapida do proprio jogo (MKW_QUICK_RACE=gp), mede e fecha pela janela
# (fechar pela janela salva o cache de pipelines). Faz backup do save uma vez. Copia o log para medicoes\mkw\<Nome>.log.
# Uso: mkw_teste.ps1 -Nome R1 [-Segundos 420] [-Env 'MKW_X=1','MKW_Y=2']
# Atencao: PowerShell nao diferencia maiusculas: cada variavel tem nome proprio ($GameDir x $proc).
param([Parameter(Mandatory = $true)][string]$Nome, [int]$Segundos = 420, [string[]]$Env = @(), [string]$GameDir = 'C:\Games\mkw-recomp-0.1.18\mkw-recomp')
$ErrorActionPreference = 'Continue'
$OutDir = 'C:\OtimizacaoPC\medicoes\mkw'; New-Item -ItemType Directory -Force $OutDir | Out-Null
$GameLog = "$GameDir\logs\mkw.log"
Start-Transcript -Path "C:\OtimizacaoPC\logs\mkw_teste_${Nome}_$(Get-Date -Format yyyyMMdd_HHmmss).log" | Out-Null
if (Get-Process mkw -ErrorAction SilentlyContinue) { 'FIM ERRO: jogo aberto'; Stop-Transcript | Out-Null; exit 1 }
$outros = Get-Process -ErrorAction SilentlyContinue | Where-Object { $_.ProcessName -match '^(FortniteClient|longshot|Triforce|kart-|RobloxPlayer|javaw|.*-Win64-Shipping)' -and $_.ProcessName -notmatch '^EOSOverlay' }
if ($outros) { 'FIM ERRO: outro jogo aberto: ' + (($outros | ForEach-Object ProcessName | Sort-Object -Unique) -join ', '); Stop-Transcript | Out-Null; exit 3 }
$bk = 'C:\OtimizacaoPC\backups\mkw_profile_ANTES_testes'
if (-not (Test-Path $bk)) { Copy-Item "$GameDir\profile" $bk -Recurse; "backup do save: $bk" }
$env:MKW_START_SCREEN = '0'; $env:MKW_LAUNCHER_PLAY = '1'; $env:MKW_QUICK_RACE = 'gp'; $env:MKW_SKIP_MOVIES = '1'
foreach ($e in $Env) { $kv = $e -split '=', 2; Set-Item "env:$($kv[0])" $kv[1]; "env $e" }
"mkw.ini: " + ((Select-String "$GameDir\mkw.ini" -Pattern '^(resolution|fps|tex_quality|quality|shadow_size|detail_distance|upscaler) =' | ForEach-Object Line) -join '; ')
$t0 = Get-Date
Start-Process -FilePath "$GameDir\mkw.exe" -WorkingDirectory $GameDir | Out-Null
$peakGB = 0.0; $minFreeGB = 99.0; $started = $false
while (((Get-Date) - $t0).TotalSeconds -lt $Segundos) {
    Start-Sleep 10
    $proc = Get-Process mkw -ErrorAction SilentlyContinue | Sort-Object PrivateMemorySize64 -Descending | Select-Object -First 1
    if (-not $proc) { "o jogo fechou sozinho aos $([int]((Get-Date)-$t0).TotalSeconds) s"; break }
    $peakGB = [math]::Max($peakGB, $proc.PrivateMemorySize64 / 1GB)
    $osInfo = Get-CimInstance Win32_OperatingSystem; $minFreeGB = [math]::Min($minFreeGB, $osInfo.FreePhysicalMemory / 1MB)
    if (-not $started -and (Test-Path $GameLog) -and (Get-Item $GameLog).LastWriteTime -gt $t0) { $started = $true; "o jogo comecou aos $([int]((Get-Date)-$t0).TotalSeconds) s" }
    if (-not $started -and ((Get-Date) - $t0).TotalSeconds -gt 90) { 'o jogo nao comecou em 90 s (parado na tela inicial?)'; break }
}
$win = Get-Process mkw -ErrorAction SilentlyContinue | Where-Object { $_.MainWindowHandle -ne 0 }
if ($win) { foreach ($w in $win) { [void]$w.CloseMainWindow() }; $waited = 0; while ((Get-Process mkw -ErrorAction SilentlyContinue) -and $waited -lt 60) { Start-Sleep 2; $waited += 2 }
    if (Get-Process mkw -ErrorAction SilentlyContinue) { 'nao fechou pela janela em 60 s: forcando'; Stop-Process -Name mkw -Force } }
Start-Sleep 2
if (-not $started) { 'FIM ERRO: sem corrida'; Stop-Transcript | Out-Null; exit 2 }
Copy-Item $GameLog "$OutDir\$Nome.log" -Force
$lines = Get-Content "$OutDir\$Nome.log"
'memoria: privada pico {0:N1} GB; RAM livre minima {1:N2} GB' -f $peakGB, $minFreeGB
'fases: ' + ((($lines | Select-String 'seq\w*: ' | Select-Object -Last 8) | ForEach-Object { $_.Line.Substring(0, [math]::Min(80, $_.Line.Length)) }) -join ' | ')
$sp = @($lines | Select-String 'game: speed ([\d.]+)x' | ForEach-Object { [double]$_.Matches[0].Groups[1].Value })
'velocidade (linhas de 5 s): ' + ($sp -join ' ')
if ($sp.Count) { 'velocidade: media {0:N2}x; ultimas 20 media {1:N2}x' -f ($sp | Measure-Object -Average).Average, ($sp | Select-Object -Last 20 | Measure-Object -Average).Average }
$lines | Select-String 'present interval|frametime: (exit|  worst)' | Select-Object -Last 8 | ForEach-Object { $_.Line.Substring(0, [math]::Min(200, $_.Line.Length)) }
'falta de VRAM: {0}; pipeline esperou: {1}; device lost/hang: {2}' -f ($lines | Select-String 'out of memory').Count, ($lines | Select-String 'waited [\d.]+ ms for its pipeline').Count, ($lines | Select-String -Pattern 'DEVICE_LOST|device lost|gpu hang').Count
'FIM OK'
Stop-Transcript | Out-Null
