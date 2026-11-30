# Diagnostico SO LEITURA (precisa de administrador). Nao muda nada.
# 1) Quanto espaco as sombras (pontos de restauracao) estao usando no C:
# 2) No diario USN do NTFS, quando os itens da Lixeira (procmon e logs do Fortnite) foram apagados
$raiz = 'C:\OtimizacaoPC'
$ts = Get-Date -Format 'yyyyMMdd_HHmmss'
Start-Transcript -Path "$raiz\logs\diag_sombras_$ts.log" -Force | Out-Null
$ok = $false
try {
    $adm = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    if (-not $adm) { throw 'precisa ser executado como administrador' }
    $ErrorActionPreference = 'Continue'
    "C: livre: {0:N2} GB" -f ((New-Object IO.DriveInfo 'C').AvailableFreeSpace / 1GB)

    "`n=== vssadmin list shadowstorage ==="
    & vssadmin.exe list shadowstorage 2>&1 | Out-String

    "=== vssadmin list shadows ==="
    & vssadmin.exe list shadows 2>&1 | Out-String

    "=== Pontos de restauracao ==="
    try { Get-ComputerRestorePoint -ErrorAction Stop | ForEach-Object { "{0}  {1}  {2}" -f $_.SequenceNumber, $_.ConvertToDateTime($_.CreationTime), $_.Description } }
    catch { "Get-ComputerRestorePoint falhou: $($_.Exception.Message)" }

    "`n=== Diario USN: itens da Lixeira apagados ($IL7RY4T.pml = procmon, $I2DLVGD = logs Fortnite) ==="
    $t0 = Get-Date
    $linhas = & fsutil.exe usn readjournal C: csv 2>$null
    "Diario lido em {0:N0} s, {1} linhas" -f ((Get-Date) - $t0).TotalSeconds, $linhas.Count
    if ($linhas.Count -gt 0) { "Cabecalho: " + ($linhas | Where-Object { $_ -match 'Usn' } | Select-Object -First 1) }
    $linhas | Select-String -SimpleMatch -Pattern 'L7RY4T', '2DLVGD' | ForEach-Object { $_.Line }
    "`nPrimeira e ultima linha do diario (para saber ate onde ele vai):"
    $linhas | Where-Object { $_ -match '^\d' } | Select-Object -First 1
    $linhas | Where-Object { $_ -match '^\d' } | Select-Object -Last 1
    $ok = $true
} catch { "ERRO: $($_.Exception.Message)" }
if ($ok) { "`nFIM OK" } else { "`nFIM ERRO" }
Stop-Transcript | Out-Null
