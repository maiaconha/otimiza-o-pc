# "Checar PC": resumo rapido em portugues, sem precisar do Claude. So leitura.
$ErrorActionPreference = 'SilentlyContinue'
$so = Get-CimInstance Win32_OperatingSystem
$livreGB = $so.FreePhysicalMemory / 1MB
$cpu = (Get-CimInstance Win32_Processor).LoadPercentage
$c = New-Object IO.DriveInfo 'C'
$gpu = Get-CimInstance Win32_VideoController | Where-Object Name -match 'Radeon'
$plano = (powercfg /getactivescheme) -replace '.*\((.*)\).*', '$1'
Write-Host "`n=== Checar PC  $(Get-Date -Format 'dd/MM HH:mm') ===`n"
Write-Host ('RAM livre: {0:N1} GB de 12   {1}' -f $livreGB, $(if ($livreGB -lt 2) { '<- POUCA: use o atalho Modo Jogo' } elseif ($livreGB -lt 4) { '(ok para jogos leves)' } else { '(boa)' }))
Write-Host ('Processador agora: {0}%   {1}' -f $cpu, $(if ($cpu -gt 30) { '<- algo esta usando a CPU parado' } else { '' }))
Write-Host ('SSD C: {0:N1} GB livres   {1}' -f ($c.AvailableFreeSpace / 1GB), $(if ($c.AvailableFreeSpace -lt 20GB) { '<- abaixo de 20 GB o SSD fica mais lento' } else { '(ok)' }))
Write-Host ('Placa de video: {0} ({1})' -f $gpu.Name, $(if ($gpu.Status -eq 'OK') { 'driver OK' } else { "PROBLEMA no driver: $($gpu.Status). Reinicie o PC." }))
Write-Host "Plano de energia: $plano"
Write-Host "`nApps que mais usam RAM agora:"
Get-Process | Group-Object ProcessName | ForEach-Object { [pscustomobject]@{ N = $_.Name; MB = [int](($_.Group | Measure-Object WorkingSet64 -Sum).Sum / 1MB) } } | Sort-Object MB -Descending | Select-Object -First 8 | ForEach-Object { Write-Host ('  {0,-28} {1,6:N0} MB' -f $_.N, $_.MB) }
$quedas = @(Get-WinEvent -FilterHashtable @{ LogName = 'System'; Id = 41, 6008; StartTime = (Get-Date).AddDays(-7) })
Write-Host ("`nDesligamentos inesperados nos ultimos 7 dias: {0}" -f $quedas.Count)
if ($quedas.Count) { $quedas | Select-Object -First 3 | ForEach-Object { Write-Host "  $($_.TimeCreated)" } }
$dumps = @(Get-ChildItem C:\Windows\Minidump -Filter *.dmp)
if ($dumps.Count) { Write-Host "Relatorios de travamento guardados: $($dumps.Count) em C:\Windows\Minidump (mande para analise)" }
Write-Host "`nPressione Enter para fechar."; [void](Read-Host)
