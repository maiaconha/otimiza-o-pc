# Fecha apps pesados antes de jogar (nao mexe em memoria de outros processos: so fecha apps que a pessoa escolheu).
param([switch]$Tudo)
$ErrorActionPreference = 'Continue'
$leves = @('ChatGPT', 'codex', 'opera', 'opera_crashreporter')
$extras = @('Spotify', 'Discord', 'Dropbox', 'iCloudServices', 'iCloudDrive', 'iTunes')
$alvos = if ($Tudo) { $leves + $extras } else { $leves }
$livreAntes = (Get-CimInstance Win32_OperatingSystem).FreePhysicalMemory / 1MB
$achados = Get-Process -Name $alvos -ErrorAction SilentlyContinue
if (-not $achados) { Write-Host 'Nenhum dos apps da lista estava aberto.' }
else {
  $nomes = $achados | ForEach-Object Name | Sort-Object -Unique
  Write-Host "Fechando: $($nomes -join ', ')"
  foreach ($n in $nomes) { taskkill.exe /IM "$n.exe" 2>$null | Out-Null }
  Start-Sleep -Seconds 4
  Get-Process -Name $alvos -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
  Start-Sleep -Seconds 2
}
$livreDepois = (Get-CimInstance Win32_OperatingSystem).FreePhysicalMemory / 1MB
Write-Host ('RAM livre: {0:N1} GB -> {1:N1} GB' -f $livreAntes, $livreDepois)
Add-Content 'C:\OtimizacaoPC\logs\modo_jogo.log' ("{0} tudo={1} livre {2:N1}->{3:N1} GB" -f (Get-Date -Format s), [bool]$Tudo, $livreAntes, $livreDepois)
Start-Sleep -Seconds 5
