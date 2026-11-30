# FASE 2, frente (d): leituras que precisam de administrador. SOMENTE LEITURA.
# Nao altera nada: so le BitLocker (status e ID do protetor), TPM, compressao de memoria
# e a lista de relatorios do kernel. NUNCA mostra a senha numerica de recuperacao.
# Como rodar (a pessoa executa e clica "Sim" no UAC):
#   Start-Process powershell.exe -Verb RunAs -ArgumentList '-NoProfile -ExecutionPolicy Bypass -File "C:\OtimizacaoPC\scripts\fase2_d_leitura_admin.ps1"'
$ErrorActionPreference = 'Continue'
$pastaLog = 'C:\OtimizacaoPC\logs'
if (-not (Test-Path $pastaLog)) { New-Item -ItemType Directory -Path $pastaLog | Out-Null }
$log = Join-Path $pastaLog ("fase2_d_leitura_admin_{0}.log" -f (Get-Date -Format 'yyyyMMdd_HHmmss'))
Start-Transcript -Path $log | Out-Null
$ok = $true
try {
    $adm = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    if (-not $adm) { throw 'Este script precisa ser executado como administrador.' }

    # 1) BitLocker: status do C: (a saida do -status nao contem a senha numerica).
    '=== BitLocker: manage-bde -status C:'
    $st = & manage-bde.exe -status C: 2>&1
    $st | ForEach-Object { "$_" }

    # 2) Protetor de recuperacao: SO o ID. A saida bruta fica so na memoria e e filtrada.
    '=== BitLocker: ID do protetor de recuperacao (sem a senha)'
    $bruto = & manage-bde.exe -protectors -get C: -Type RecoveryPassword 2>&1
    $ids = @($bruto | ForEach-Object { "$_" } | Where-Object { $_ -match '^\s*ID:\s*\{[0-9A-Fa-f\-]+\}\s*$' } | ForEach-Object { $_.Trim() })
    if ($ids.Count -gt 0) { $ids } else { 'Nenhum protetor do tipo senha de recuperacao encontrado (ou BitLocker desligado).' }
    Remove-Variable bruto -ErrorAction SilentlyContinue

    # 3) TPM (para saber se "Load UEFI Defaults" ou atualizar a BIOS pode afetar o fTPM).
    '=== TPM (Get-Tpm)'
    try { Get-Tpm -ErrorAction Stop | Select-Object TpmPresent, TpmReady, TpmEnabled, TpmActivated, TpmOwned, ManufacturerIdTxt, ManufacturerVersion | Format-List | Out-String -Width 160 }
    catch { "Get-Tpm falhou (WMI danificado?): $($_.Exception.Message)" }

    # 4) Compressao de memoria (o processo "Memory Compression" nao aparece; SysMain esta desativado).
    '=== Compressao de memoria (Get-MMAgent)'
    try { Get-MMAgent -ErrorAction Stop | Format-List | Out-String -Width 160 }
    catch { "Get-MMAgent falhou (classes MSFT_* danificadas?): $($_.Exception.Message)" }
    try { Get-Service SysMain -ErrorAction Stop | Select-Object Name, Status, StartType | Format-Table -AutoSize | Out-String }
    catch { "SysMain: $($_.Exception.Message)" }

    # 5) Relatorios do kernel (travamentos de hardware/driver registrados sem tela azul).
    '=== C:\Windows\LiveKernelReports (nomes, tamanhos e datas)'
    try { Get-ChildItem 'C:\Windows\LiveKernelReports' -Recurse -Force -ErrorAction Stop | Select-Object FullName, Length, LastWriteTime | Format-Table -AutoSize | Out-String -Width 200 }
    catch { "LiveKernelReports: $($_.Exception.Message)" }

    # 6) Configuracao de despejo de memoria (so leitura).
    '=== CrashControl'
    Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\CrashControl' | Select-Object CrashDumpEnabled, AutoReboot, MinidumpDir, DumpFile | Format-List | Out-String
} catch {
    $ok = $false
    "ERRO: $($_.Exception.Message)"
}
if ($ok) { 'FIM OK' } else { 'FIM ERRO' }
Stop-Transcript | Out-Null
