# Somente leitura, sem administrador. Rodar depois de reiniciar o PC.
# Confere: tempo desde o boot, DiagTrack, hora do Windows (fonte NTP e diferenca para a Microsoft)
# e se o Windows passou a devolver TriggeredFlightIds/FlightIds (o campo que o app Xbox manda vazio).
$raiz = 'C:\OtimizacaoPC'
Start-Transcript -Path "$raiz\logs\xbox_cloud_teste_$(Get-Date -Format yyyyMMdd_HHmmss).log" -Force | Out-Null
$ok = $false
try {
    $boot = (Get-CimInstance Win32_OperatingSystem).LastBootUpTime
    "Boot: $boot (ha $([int]((Get-Date) - $boot).TotalMinutes) min)"
    foreach ($s in 'DiagTrack', 'W32Time', 'XblAuthManager', 'XboxNetApiSvc', 'GamingServices') {
        $c = Get-CimInstance Win32_Service -Filter "Name='$s'"; "{0,-16} {1,-8} {2}" -f $s, $c.State, $c.StartMode
    }
    '=== Hora ==='
    & w32tm.exe /query /status 2>&1 | Select-String 'Fonte|Source|Ultima|Last' | ForEach-Object { $_.Line.Trim() }
    try {
        $r = Invoke-WebRequest -Uri 'https://www.microsoft.com' -Method Head -UseBasicParsing -TimeoutSec 15
        "Diferenca para o servidor: {0:N1} s" -f ((Get-Date).ToUniversalTime() - [DateTime]::Parse($r.Headers['Date']).ToUniversalTime()).TotalSeconds
    } catch { "Diferenca: nao medida ($($_.Exception.Message))" }
    '=== Lista de testes do Windows (AnalyticsInfo) ==='
    Add-Type -AssemblyName System.Runtime.WindowsRuntime
    $asTask = ([System.WindowsRuntimeSystemExtensions].GetMethods() | Where-Object { $_.Name -eq 'AsTask' -and $_.GetParameters().Count -eq 1 -and $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncOperation`1' })[0]
    $null = [Windows.System.Profile.AnalyticsInfo, Windows.System.Profile, ContentType = WindowsRuntime]
    $keys = [System.Collections.Generic.List[string]]::new(); 'TriggeredFlightIds', 'FlightIds' | ForEach-Object { $keys.Add($_) }
    $m = $asTask.MakeGenericMethod([System.Collections.Generic.IReadOnlyDictionary[string, string]])
    $t = $m.Invoke($null, @([Windows.System.Profile.AnalyticsInfo]::GetSystemPropertiesAsync($keys))); [void]$t.Wait(15000)
    $d = @{}; foreach ($kv in $t.Result) { $d[$kv.Key] = $kv.Value }
    foreach ($k in $keys) { if ($d.ContainsKey($k)) { "  {0,-20} PRESENTE ({1} caracteres)" -f $k, ([string]$d[$k]).Length } else { "  {0,-20} AUSENTE" -f $k } }
    $ok = $true
} catch { "ERRO: $($_.Exception.Message)" }
if ($ok) { "`nFIM OK" } else { "`nFIM ERRO" }
Stop-Transcript | Out-Null
