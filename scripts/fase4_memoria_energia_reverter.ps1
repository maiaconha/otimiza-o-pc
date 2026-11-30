# Desfaz o fase4_memoria_energia.ps1 a partir do estado salvo. Precisa de administrador (exceto -DryRun).
param([switch]$DryRun, [string]$Pasta = '')

$ErrorActionPreference = 'Stop'
$raiz = 'C:\OtimizacaoPC'
$ts = Get-Date -Format 'yyyyMMdd_HHmmss'
Start-Transcript -Path "$raiz\logs\fase4_memoria_energia_reverter_$ts.log" -Force | Out-Null
$equilibrado = '381b4222-f694-41f0-9685-ff5bb260df2e'
$falhas = 0
$ok = $false
function Acao([string]$descricao, [scriptblock]$bloco) {
    if ($DryRun) { "[DRYRUN] $descricao"; return }
    try { & $bloco; "OK   $descricao" } catch { $script:falhas++; "FALHA $descricao -> $($_.Exception.Message)" }
}
try {
    if (-not $Pasta) { $Pasta = (Get-Content "$raiz\backups\fase4_energia\ultimo.txt" -ErrorAction Stop | Select-Object -First 1).Trim() }
    $e = Get-Content "$Pasta\estado_antes.json" -Raw | ConvertFrom-Json
    "Restaurando a partir de $Pasta (estado de $($e.Criado))"

    $inicio = switch ([int]$e.SysMainStart) { 2 { 'auto' } 3 { 'demand' } 4 { 'disabled' } default { $null } }
    if ($inicio) { Acao "SysMain: inicio -> $inicio" { & sc.exe config SysMain start= $inicio | Out-Null; if ($LASTEXITCODE -ne 0) { throw "sc config retornou $LASTEXITCODE" } } }
    if ($e.MemoryCompression -eq $false) { Acao 'Compressao de memoria: desligar' { Disable-MMAgent -MemoryCompression -ErrorAction Stop } }
    if ($e.SysMainStart -eq 4) { Acao 'SysMain: parar' { Stop-Service SysMain -Force -ErrorAction Stop } }
    if ($null -ne $e.CrashDumpEnabled) { Acao "CrashDumpEnabled -> $($e.CrashDumpEnabled)" { Set-ItemProperty -LiteralPath 'HKLM:\SYSTEM\CurrentControlSet\Control\CrashControl' -Name CrashDumpEnabled -Value ([int]$e.CrashDumpEnabled) -Type DWord } }
    if ($null -ne $e.MaintenanceDisabled) { Acao "MaintenanceDisabled -> $($e.MaintenanceDisabled)" { Set-ItemProperty -LiteralPath 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Schedule\Maintenance' -Name MaintenanceDisabled -Value ([int]$e.MaintenanceDisabled) -Type DWord } }
    if ($null -ne $e.EquilibradoMinAC) { Acao "Equilibrado minimo -> $($e.EquilibradoMinAC)%/$($e.EquilibradoMinDC)%" { & powercfg.exe /setacvalueindex $equilibrado SUB_PROCESSOR PROCTHROTTLEMIN ([int]$e.EquilibradoMinAC); & powercfg.exe /setdcvalueindex $equilibrado SUB_PROCESSOR PROCTHROTTLEMIN ([int]$e.EquilibradoMinDC) } }
    if ($e.PlanoAtivo) { Acao "Plano ativo -> $($e.PlanoAtivo)" { & powercfg.exe /setactive $e.PlanoAtivo; if ($LASTEXITCODE -ne 0) { throw 'setactive falhou' } } }
    'O TRIM feito nao precisa (nem pode) ser desfeito.'
    if ($falhas -gt 0) { throw "$falhas item(ns) falharam." }
    $ok = $true
} catch {
    "ERRO: $($_.Exception.Message)"
} finally {
    if ($ok) { 'FIM OK' } else { 'FIM ERRO' }
    Stop-Transcript | Out-Null
}
