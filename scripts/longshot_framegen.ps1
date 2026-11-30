param([ValidateSet('com','sem')][string]$Modo='sem')
$ErrorActionPreference='Stop'
$ini="$env:LOCALAPPDATA\Longshot\data\profiles\default\settings.ini"
if (Get-Process longshot -ErrorAction SilentlyContinue) { Write-Host 'O Zelda ja esta aberto. Feche e tente de novo.'; Start-Sleep 5; exit 1 }
$bk="C:\OtimizacaoPC\backups\longshot_settings_ANTES_framegen.ini"
if (-not (Test-Path $bk)) { Copy-Item $ini $bk }
$fg = if ($Modo -eq 'com') { 2 } else { 0 }
$by = if ($Modo -eq 'com') { 1 } else { 0 }  # 1 = Built-in FG (FSR 3.1 = 0 trava a tela na RX 570, 30/11)
$want=[ordered]@{ 'frame_generation'=$fg; 'frame_generation_by'=$by; 'frame_rate_cap'=-1 }
$lines=[IO.File]::ReadAllLines($ini)
foreach($k in $want.Keys){ $i=[Array]::FindIndex($lines,[Predicate[string]]{ param($l) $l -like "$k=*" }); if($i -ge 0){ $lines[$i]="$k=$($want[$k])" } else { $lines+= "$k=$($want[$k])" } }
[IO.File]::WriteAllLines($ini,$lines)
Add-Content C:\OtimizacaoPC\logs\longshot_framegen_atalho.log "$(Get-Date -Format s) modo=$Modo frame_generation=$fg"
Write-Host "Framegen: $Modo (30 FPS reais). Abrindo o launcher, clique em Play."
Start-Process "$env:LOCALAPPDATA\Programs\LongshotLauncher\LongshotLauncher.exe"