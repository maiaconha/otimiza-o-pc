# Monta uma nightly do Longshot numa pasta separada, sem Launcher e sem perfil (longshot-builder dev build), para medir
# sem tocar na v3.2.0. Tudo (work, store, cache) fica em C:\Games\LongshotNightly. Log em logs\; termina com FIM OK / FIM ERRO.
param([string]$Builder = 'C:\Games\LongshotNightly\download\longshot-builder-nightly-909-4a266e78-windows-x64.exe',
      [string]$Nome = '909', [int]$Jobs = 4)
$ErrorActionPreference = 'Continue'
$Base = 'C:\Games\LongshotNightly'; $stamp = Get-Date -Format yyyyMMdd_HHmmss
Start-Transcript -Path "C:\OtimizacaoPC\logs\longshot_nightly_montar_${Nome}_$stamp.log" | Out-Null
$t0 = Get-Date; "inicio $t0; jobs $Jobs; C: livre {0:N1} GB" -f ((New-Object IO.DriveInfo 'C').AvailableFreeSpace / 1GB)
$buildLog = "C:\OtimizacaoPC\logs\longshot_nightly_build_${Nome}_$stamp.txt"
$args2 = @('dev', 'build', '--game', 'C:\Roms\NS2\zelda oot.nup', '--out', "$Base\$Nome", '--work', "$Base\work", '--store', "$Base\store",
           '--cache', "$Base\cache", '--jobs', "$Jobs", '--no-prepare-shaders', '--log', $buildLog)
$proc = Start-Process -FilePath $Builder -ArgumentList ($args2 | ForEach-Object { if ($_ -match ' ') { "`"$_`"" } else { $_ } }) -WorkingDirectory $Base -PassThru -Wait -NoNewWindow
'fim {0}; {1:N0} min; codigo {2}; C: livre {3:N1} GB' -f (Get-Date), ((Get-Date) - $t0).TotalMinutes, $proc.ExitCode, ((New-Object IO.DriveInfo 'C').AvailableFreeSpace / 1GB)
if (Test-Path $buildLog) { Get-Content $buildLog -Tail 15 }
Get-ChildItem "$Base\$Nome" -Filter '*.exe' -Recurse -ErrorAction SilentlyContinue | Select-Object -First 4 FullName, Length, LastWriteTime | Format-Table -AutoSize | Out-String -Width 220
if ($proc.ExitCode -eq 0) { 'FIM OK' } else { 'FIM ERRO' }
Stop-Transcript | Out-Null
