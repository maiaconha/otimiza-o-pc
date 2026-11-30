# Cria um ponto de restauracao do Windows e confere se ele apareceu. Precisa de administrador.
# Uso: ponto_restauracao.ps1 -Descricao "OtimizacaoPC antes de X"
param([string]$Descricao = 'OtimizacaoPC antes de ajustes')
$raiz = 'C:\OtimizacaoPC'
Start-Transcript -Path "$raiz\logs\ponto_restauracao_$(Get-Date -Format yyyyMMdd_HHmmss).log" -Force | Out-Null
$ok = $true
try {
    $sr = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\SystemRestore'
    $freqAntes = (Get-ItemProperty -LiteralPath $sr -Name SystemRestorePointCreationFrequency -ErrorAction SilentlyContinue).SystemRestorePointCreationFrequency
    Enable-ComputerRestore -Drive 'C:\' -ErrorAction Stop
    Set-ItemProperty -LiteralPath $sr -Name SystemRestorePointCreationFrequency -Value 0 -Type DWord
    try {
        Checkpoint-Computer -Description $Descricao -RestorePointType MODIFY_SETTINGS -ErrorAction Stop
    } finally {
        if ($null -eq $freqAntes) { Remove-ItemProperty -LiteralPath $sr -Name SystemRestorePointCreationFrequency -ErrorAction SilentlyContinue }
        else { Set-ItemProperty -LiteralPath $sr -Name SystemRestorePointCreationFrequency -Value $freqAntes -Type DWord }
    }
    $rp = Get-ComputerRestorePoint -ErrorAction Stop | Sort-Object SequenceNumber -Descending | Select-Object -First 1
    if (-not $rp -or $rp.Description -ne $Descricao) { throw 'O ponto de restauracao novo nao apareceu.' }
    "Ponto de restauracao n. $($rp.SequenceNumber): '$($rp.Description)' em $([Management.ManagementDateTimeConverter]::ToDateTime($rp.CreationTime))"
} catch { $ok = $false; "ERRO: $($_.Exception.Message)" }
if ($ok) { "`nFIM OK" } else { "`nFIM ERRO" }
Stop-Transcript | Out-Null
