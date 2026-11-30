# Teste automatico do Kart Recomp (copia do SSD): aperta A a cada 1,5 s por -SegundosMenu (passa os menus ate um Grand Prix,
# como no MKW), deixa correr ate -Segundos, fecha pela janela e resume o host.log (fps por janela, piores quadros, VRAM).
# Uso: kart_teste.ps1 -Nome K1 [-Segundos 480] [-SegundosMenu 120] [-Env 'HOST_TEX_SCALE=50']
param([Parameter(Mandatory = $true)][string]$Nome, [int]$Segundos = 480, [int]$SegundosMenu = 120, [string[]]$Env = @(),
      [string]$Repo = 'C:\Games\KartRecomp\kart-recomp-0.2.1-novo')
$ErrorActionPreference = 'Continue'
$KartOut = "$Repo\host\out"; $KartLog = "$KartOut\user-1.8.0\host.log"
$OutDir = 'C:\OtimizacaoPC\medicoes\kart'; New-Item -ItemType Directory -Force $OutDir | Out-Null
Start-Transcript -Path "C:\OtimizacaoPC\logs\kart_teste_${Nome}_$(Get-Date -Format yyyyMMdd_HHmmss).log" | Out-Null
$outros = Get-Process -ErrorAction SilentlyContinue | Where-Object { $_.ProcessName -match '^(mkw|kart-|FortniteClient|longshot|Triforce)' }
if ($outros) { 'FIM ERRO: jogo aberto: ' + (($outros.ProcessName | Sort-Object -Unique) -join ', '); Stop-Transcript | Out-Null; exit 1 }
$bk = 'C:\OtimizacaoPC\backups\kart_user_ANTES_testes'; if (-not (Test-Path $bk) -and (Test-Path "$KartOut\user-1.8.0")) { Copy-Item "$KartOut\user-1.8.0" $bk -Recurse; "backup do save: $bk" }
$inputFile = "$env:TEMP\kart_input_$Nome.txt"; Set-Content $inputFile '' -Encoding ASCII
$env:HOST_INPUT_FILE = $inputFile
foreach ($e in $Env) { $kv = $e -split '=', 2; Set-Item "env:$($kv[0])" $kv[1]; "env $e" }
$t0 = Get-Date
$proc = Start-Process -FilePath "$KartOut\kart-1.8.0.exe" -WorkingDirectory $KartOut -PassThru
$peakGB = 0.0; $minFreeGB = 99.0; $presses = 0; $loops = 0; $fatal = $false
while (((Get-Date) - $t0).TotalSeconds -lt $Segundos -and -not $proc.HasExited) {
    $el = ((Get-Date) - $t0).TotalSeconds
    if ($el -gt 15 -and $el -lt (15 + $SegundosMenu)) { Add-Content $inputFile '0:A:0.15' -Encoding ASCII; $presses++ }
    Start-Sleep -Milliseconds 1500
    $loops++
    if ($loops % 7 -eq 0) {
        $kp = Get-Process -Id $proc.Id -ErrorAction SilentlyContinue
        if ($kp) { $peakGB = [math]::Max($peakGB, $kp.PrivateMemorySize64 / 1GB); if ($kp.MainWindowTitle -match '(?i)fatal|error') { $fatal = $true; "janela de erro: '$($kp.MainWindowTitle)' aos $([int]$el) s"; break } }
        $osInfo = Get-CimInstance Win32_OperatingSystem; $minFreeGB = [math]::Min($minFreeGB, $osInfo.FreePhysicalMemory / 1MB)
    }
}
if ($fatal) { Stop-Process -Id $proc.Id -Force -ErrorAction SilentlyContinue; Start-Sleep 2 }
if ($proc.HasExited) { "o jogo fechou sozinho aos $([int]((Get-Date)-$t0).TotalSeconds) s (codigo $($proc.ExitCode))" }
else { [void]$proc.CloseMainWindow(); $w = 0; while (-not $proc.HasExited -and $w -lt 40) { Start-Sleep 2; $w += 2 }; if (-not $proc.HasExited) { 'forcando'; Stop-Process -Id $proc.Id -Force } }
Start-Sleep 2
Copy-Item $KartLog "$OutDir\$Nome.log" -Force -ErrorAction SilentlyContinue
$lines = Get-Content "$OutDir\$Nome.log" -ErrorAction SilentlyContinue
"A apertado $presses vezes; memoria privada pico {0:N1} GB; RAM livre minima {1:N2} GB" -f $peakGB, $minFreeGB
$fps = @($lines | Select-String 'nvk: ([\d.]+) fps' | ForEach-Object { [double]$_.Matches[0].Groups[1].Value })
'fps por janela (' + $fps.Count + '): ' + (($fps | Select-Object -Last 40) -join ' ')
if ($fps.Count) { 'fps ultimas 20 janelas: media {0:N1}, min {1:N1}' -f ($fps | Select-Object -Last 20 | Measure-Object -Average).Average, ($fps | Select-Object -Last 20 | Measure-Object -Minimum).Minimum }
'VRAM cheia: {0}; stall: {1}; device lost: {2}; crash: {3}' -f ($lines | Select-String 'VRAM full').Count, ($lines | Select-String 'stall: no frame').Count, ($lines | Select-String -Pattern 'DEVICE_LOST|device lost').Count, ($lines | Select-String -Pattern 'crash|exception|fatal' ).Count
$lines | Select-Object -Last 6 | ForEach-Object { $_.Substring(0, [math]::Min(200, $_.Length)) }
'FIM OK'
Stop-Transcript | Out-Null
