# Consulta so leitura: pede ao Windows as chaves de "flights" como o app Xbox pede. Grava o resultado em -Saida.
param([string]$Saida = 'C:\OtimizacaoPC\logs\consulta_flights.txt')
Add-Type -AssemblyName System.Runtime.WindowsRuntime
$asTask = ([System.WindowsRuntimeSystemExtensions].GetMethods() | Where-Object { $_.Name -eq 'AsTask' -and $_.GetParameters().Count -eq 1 -and $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncOperation`1' })[0]
$null = [Windows.System.Profile.AnalyticsInfo, Windows.System.Profile, ContentType = WindowsRuntime]
$out = @("PID=$PID inicio=$(Get-Date -Format HH:mm:ss.fff)")
foreach ($lista in @(@('TriggeredFlightIds'), @('TriggeredFlightIds', 'expId', 'FX_FlightIds', 'MX_FlightIds'))) {
    $keys = [System.Collections.Generic.List[string]]::new(); $lista | ForEach-Object { $keys.Add($_) }
    $m = $asTask.MakeGenericMethod([System.Collections.Generic.IReadOnlyDictionary[string, string]])
    $t = $m.Invoke($null, @([Windows.System.Profile.AnalyticsInfo]::GetSystemPropertiesAsync($keys))); [void]$t.Wait(20000)
    $d = @{}; foreach ($kv in $t.Result) { $d[$kv.Key] = $kv.Value }
    $out += "pedido: " + ($lista -join ',') + " -> " + (($lista | ForEach-Object { if ($d.ContainsKey($_)) { "$_=[" + ([string]$d[$_]).Length + "]" } else { "$_=AUSENTE" } }) -join ' ')
}
$out += "fim=$(Get-Date -Format HH:mm:ss.fff)"
$out | Out-File $Saida -Encoding utf8
