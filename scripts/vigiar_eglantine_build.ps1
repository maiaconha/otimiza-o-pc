# SO LEITURA. Acompanha a "Tester build" do eglantine e termina quando ela acabar (sucesso, erro ou janela fechada).
# Uso: vigiar_eglantine_build.ps1 [-MaxMin 180]
param([int]$MaxMin = 180)
$t = "$env:LOCALAPPDATA\eglantine-tester"
$inicio = Get-Date
$ultimo = ''
function Builder { Get-CimInstance Win32_Process -Filter "Name='eglantine.exe'" -ErrorAction SilentlyContinue | Where-Object { $_.CommandLine -match '--tester-build' } }
function Instalador { Get-Process winget, vs_BuildTools, vs_setup_bootstrapper, setup, winsdksetup, cmake, ninja, cl, link -ErrorAction SilentlyContinue }
while ($true) {
    $lg = Get-ChildItem "$t\logs" -Force -ErrorAction SilentlyContinue | Sort-Object LastWriteTime | Select-Object -Last 1
    $fim = if ($lg) { (Get-Content $lg.FullName -Tail 3 -ErrorAction SilentlyContinue) -join ' | ' } else { '' }
    if ($fim -ne $ultimo) { "{0:HH:mm:ss}  C: {1:N1} GB livre  {2}" -f (Get-Date), ((New-Object IO.DriveInfo 'C').AvailableFreeSpace / 1GB), $fim; $ultimo = $fim }
    $b = Builder
    if ($lg -and ((Get-Content $lg.FullName -Tail 5 -ErrorAction SilentlyContinue) -join "`n") -match '(?i)\b(installed .* from|build (succeeded|finished|complete)|already up to date|failed|error:|cancelled|canceled)\b') {
        "`nEstado final detectado no log $($lg.Name):"; Get-Content $lg.FullName -Tail 15; break
    }
    if (-not $b -and -not (Instalador)) { "`nA janela Tester build fechou. Ultimas linhas do log $($lg.Name):"; if ($lg) { Get-Content $lg.FullName -Tail 15 }; break }
    if (((Get-Date) - $inicio).TotalMinutes -gt $MaxMin) { "`nTempo maximo ($MaxMin min) atingido; build ainda rodando."; break }
    Start-Sleep -Seconds 30
}
"C: livre ao final: {0:N2} GB" -f ((New-Object IO.DriveInfo 'C').AvailableFreeSpace / 1GB)
