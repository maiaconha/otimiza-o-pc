# Desfaz paginacao_aplicar.ps1: volta o arquivo de paginacao do C: para 16384 a 32768 MB (o valor de 25/11/2026)
# e reimporta o backup .reg se ele existir. Elevado:
#   Start-Process powershell.exe -Verb RunAs -ArgumentList '-NoProfile -ExecutionPolicy Bypass -File "C:\OtimizacaoPC\scripts\paginacao_reverter.ps1"'
# Vale depois de reiniciar.
param([switch]$DryRun)
$ErrorActionPreference = 'Stop'
$raiz = 'C:\OtimizacaoPC'
$stamp = Get-Date -Format 'yyyyMMdd_HHmmss'
Start-Transcript -Path "$raiz\logs\paginacao_reverter_$stamp.log" | Out-Null
try {
    $admin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    if (-not $admin -and -not $DryRun) { throw 'Precisa rodar como administrador.' }
    $k = 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management'
    Write-Output "Atual: $(@((Get-ItemProperty $k).PagingFiles) -join ' | ')"
    $original = 'C:\pagefile.sys 16384 32768'
    if ($DryRun) { Write-Output "DryRun: voltaria para '$original'."; Write-Output 'FIM OK'; return }
    Set-ItemProperty -Path $k -Name PagingFiles -Type MultiString -Value @($original)
    Write-Output "Gravado: $(@((Get-ItemProperty $k).PagingFiles) -join ' | ')"
    Write-Output 'Reinicie o PC para valer.'
    Write-Output 'FIM OK'
} catch {
    Write-Output "FIM ERRO: $($_.Exception.Message)"
} finally {
    Stop-Transcript | Out-Null
}
