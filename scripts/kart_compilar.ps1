# Compila o Kart Recomp do zero (release oficial 0.2.1 em C:\Games\KartRecomp\kart-recomp-0.2.1-novo) pelo proprio launcher:
# --setup (Python, .NET e LLVM MinGW dentro do repositorio) e --build, com BUILD_MP=4 para caber nos 12 GB de RAM.
# Roda em processo proprio (sobrevive ao app reiniciar). Log em logs\kart_compilar_*.log; termina com FIM OK / FIM ERRO.
param([int]$Processos = 4)
$ErrorActionPreference = 'Continue'
$Repo = 'C:\Games\KartRecomp\kart-recomp-0.2.1-novo'
Start-Transcript -Path "C:\OtimizacaoPC\logs\kart_compilar_$(Get-Date -Format yyyyMMdd_HHmmss).log" | Out-Null
$t0 = Get-Date
Get-Content "$Repo\local.cfg"
$env:BUILD_MP = "$Processos"
$launcher = "$Repo\launcher\out\launcher.exe"
"inicio: $t0; BUILD_MP=$Processos"
$proc = Start-Process -FilePath $launcher -ArgumentList '--setup', '--build', '--quit' -WorkingDirectory $Repo -PassThru -Wait
'fim: {0}; duracao {1:N0} min; codigo {2}' -f (Get-Date), ((Get-Date) - $t0).TotalMinutes, $proc.ExitCode
$exe = Get-ChildItem "$Repo\host\out" -Filter 'kart-*.exe' -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending | Select-Object -First 1
if ($exe) { 'exe: {0} {1:N1} MB {2}' -f $exe.Name, ($exe.Length / 1MB), $exe.LastWriteTime }
Get-ChildItem $Repo -Recurse -Filter '*.log' -ErrorAction SilentlyContinue | Where-Object { $_.LastWriteTime -gt $t0 } | Sort-Object LastWriteTime -Descending | Select-Object -First 5 | ForEach-Object { "log: $($_.FullName)" }
if ($exe -and $exe.LastWriteTime -gt $t0 -and $proc.ExitCode -eq 0) { 'FIM OK' } else { 'FIM ERRO' }
Stop-Transcript | Out-Null
