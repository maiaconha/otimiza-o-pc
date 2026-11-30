# Remove o Gaming Services de todos os usuarios (correcao oficial para 0x80073CFB). Precisa de administrador.
# Depois o Claude reinstala pela Microsoft Store (winget msstore 9MWPM2CQNLHN) na conta da pessoa.
$raiz = 'C:\OtimizacaoPC'
$ts = Get-Date -Format 'yyyyMMdd_HHmmss'
Start-Transcript -Path "$raiz\logs\gamingservices_reinstalar_$ts.log" -Force | Out-Null
$ok = $false
try {
    $antes = Get-AppxPackage -AllUsers Microsoft.GamingServices
    "Antes: " + (($antes | ForEach-Object { "$($_.PackageFullName)" }) -join ', ')
    Get-Process -Name XboxPcApp, XboxPcAppFT, XboxPcTray, XboxGameBarWidgets -ErrorAction SilentlyContinue | Stop-Process -Force
    Stop-Service GamingServicesNet, GamingServices -Force -ErrorAction SilentlyContinue
    $antes | Remove-AppxPackage -AllUsers -ErrorAction Stop
    Start-Sleep -Seconds 3
    $depois = Get-AppxPackage -AllUsers Microsoft.GamingServices
    "Depois: " + $(if ($depois) { ($depois | ForEach-Object PackageFullName) -join ', ' } else { 'removido' })
    $ok = -not $depois
} catch { "ERRO: $($_.Exception.Message)" }
if ($ok) { "`nFIM OK" } else { "`nFIM ERRO" }
Stop-Transcript | Out-Null
