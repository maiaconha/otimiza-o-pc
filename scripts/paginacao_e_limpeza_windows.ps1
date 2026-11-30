# Arquivo de paginacao 18-36 GB fixo -> 8 GB inicial, 24 GB maximo (nao desliga a paginacao) + limpeza oficial do Windows (DISM).
# Aprovado pela pessoa em 2026-11-13. Precisa de administrador. Vale depois de reiniciar.
# Ordem: backup do registro -> ponto de restauracao -> paginacao -> conferencia -> DISM StartComponentCleanup.
# Reverter: paginacao_reverter.ps1 (importa o backup .reg).
param([switch]$DryRun, [int]$InicialMB = 8192, [int]$MaximoMB = 24576)
$raiz = 'C:\OtimizacaoPC'
$ts = Get-Date -Format 'yyyyMMdd_HHmmss'
Start-Transcript -Path "$raiz\logs\paginacao_e_limpeza_windows_$ts.log" -Force | Out-Null
$ok = $true
function Livre { [math]::Round((Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='C:'").FreeSpace / 1GB, 2) }
try {
    $chave = 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management'
    $antes = (Get-ItemProperty $chave).PagingFiles
    "Paginacao antes: $antes | C: livre $(Livre) GB"
    $novo = "c:\pagefile.sys $InicialMB $MaximoMB"
    if ($DryRun) { "[DryRun] backup reg, ponto de restauracao, PagingFiles -> '$novo', DISM /StartComponentCleanup"; return }

    # 1. Backup
    $bk = "$raiz\backups\paginacao\$ts"; New-Item -ItemType Directory -Force $bk | Out-Null
    & reg.exe export 'HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management' "$bk\MemoryManagement.reg" /y 2>$null | Out-Null
    if ($LASTEXITCODE -ne 0 -or -not (Test-Path "$bk\MemoryManagement.reg")) { throw 'Backup do registro falhou.' }
    Set-Content "$raiz\backups\paginacao\ultimo.txt" $bk
    "Backup: $bk\MemoryManagement.reg"

    # 2. Ponto de restauracao
    $sr = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\SystemRestore'
    $freq = (Get-ItemProperty -LiteralPath $sr -Name SystemRestorePointCreationFrequency -ErrorAction SilentlyContinue).SystemRestorePointCreationFrequency
    Enable-ComputerRestore -Drive 'C:\' -ErrorAction Stop
    Set-ItemProperty -LiteralPath $sr -Name SystemRestorePointCreationFrequency -Value 0 -Type DWord
    try { Checkpoint-Computer -Description 'OtimizacaoPC antes da paginacao' -RestorePointType MODIFY_SETTINGS -ErrorAction Stop }
    finally { if ($null -eq $freq) { Remove-ItemProperty -LiteralPath $sr -Name SystemRestorePointCreationFrequency -ErrorAction SilentlyContinue } else { Set-ItemProperty -LiteralPath $sr -Name SystemRestorePointCreationFrequency -Value $freq -Type DWord } }
    $rp = Get-ComputerRestorePoint | Sort-Object SequenceNumber -Descending | Select-Object -First 1
    if (-not $rp -or $rp.Description -ne 'OtimizacaoPC antes da paginacao') { throw 'Ponto de restauracao nao apareceu. Nada foi mudado.' }
    "Ponto de restauracao n. $($rp.SequenceNumber) criado."

    # 3. Paginacao
    Set-ItemProperty -Path $chave -Name PagingFiles -Value ([string[]]@($novo)) -Type MultiString
    $lido = (Get-ItemProperty $chave).PagingFiles
    if ($lido -ne $novo) { throw "Conferencia falhou: lido '$lido'" }
    "Paginacao depois: $lido (vale apos reiniciar; libera ~$([math]::Round((18432 - $InicialMB)/1024,1)) GB)"

    # 4. Limpeza oficial de componentes do Windows
    "DISM /StartComponentCleanup (pode levar varios minutos)..."
    $o = & dism.exe /Online /Cleanup-Image /StartComponentCleanup /NoRestart 2>&1
    $o | Where-Object { $_ -match '\S' } | Select-Object -Last 5 | ForEach-Object { "   $_" }
    if ($LASTEXITCODE -ne 0) { "AVISO: DISM terminou com codigo $LASTEXITCODE (a paginacao ja foi aplicada)." }
    "C: livre agora: $(Livre) GB (a paginacao so libera espaco depois de reiniciar)"
} catch { $ok = $false; "ERRO: $($_.Exception.Message)" }
if ($ok) { "`nFIM OK" } else { "`nFIM ERRO" }
Stop-Transcript | Out-Null
