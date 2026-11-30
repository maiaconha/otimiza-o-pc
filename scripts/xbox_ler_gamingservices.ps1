# Somente leitura. Precisa de administrador.
# Grava no disco o que o rastreamento do Gaming Services tem na memoria (logman -fd), copia o .etl
# e converte para XML, para o Claude procurar o motivo do erro de token (0x80070057) do app Xbox.
$raiz = 'C:\OtimizacaoPC'
$ts = Get-Date -Format 'yyyyMMdd_HHmmss'
Start-Transcript -Path "$raiz\logs\xbox_ler_gamingservices_$ts.log" -Force | Out-Null
$ok = $false
try {
    $dest = "$raiz\logs\gamingservices_$ts"
    New-Item -ItemType Directory -Force -Path $dest | Out-Null
    & logman.exe update GamingServices -fd -ets 2>&1
    Start-Sleep -Seconds 2
    Copy-Item 'C:\Windows\System32\LogFiles\WMI\GamingServices.etl' "$dest\GamingServices.etl" -Force
    & tracerpt.exe "$dest\GamingServices.etl" -o "$dest\GamingServices.xml" -of XML -lr -y 2>&1 | Select-Object -Last 3
    & icacls.exe $dest /grant "*S-1-5-32-545:(OI)(CI)R" /T 2>&1 | Select-Object -Last 1
    Get-ChildItem $dest | Select-Object Name, Length | Format-Table -AutoSize | Out-String
    $ok = $true
} catch { "ERRO: $($_.Exception.Message)" }
if ($ok) { "`nFIM OK" } else { "`nFIM ERRO" }
Stop-Transcript | Out-Null
