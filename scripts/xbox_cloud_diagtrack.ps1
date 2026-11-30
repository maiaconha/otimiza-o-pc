# Xbox Cloud Gaming - parte 2. Precisa de administrador (exceto -DryRun).
# Causa (log do Gaming Services, 2026-11-10 22:26): "GetTokenAndSignatureSilentlyAsync: STRING header.value must not be null or empty".
# O app Xbox monta o cabecalho x-ms-ostriggeredflightids com AnalyticsInfo.GetSystemPropertiesAsync("TriggeredFlightIds").
# Com o servico de diagnostico DiagTrack Desativado (imagem X-Lite), o Windows nao devolve essa chave, o cabecalho vai vazio,
# o login recusa, a configuracao do Cloud Gaming nao carrega e o player fica preto.
# O que faz: DiagTrack Desativado -> Automatico (padrao do Windows) e iniciado; depois mede se a chave aparece.
# Ponto de restauracao: n. 45 (criado as 22:17 pelo xbox_cloud_corrigir.ps1, antes de qualquer mudanca desta noite).
# Reverter: xbox_cloud_diagtrack_reverter.ps1 -Pasta backups\xbox_cloud_diagtrack\<data>
param([switch]$DryRun)

$ErrorActionPreference = 'Stop'
$raiz = 'C:\OtimizacaoPC'
$ts = Get-Date -Format 'yyyyMMdd_HHmmss'
$modo = if ($DryRun) { 'DRYRUN' } else { 'APLICAR' }
Start-Transcript -Path "$raiz\logs\xbox_cloud_diagtrack_${modo}_$ts.log" -Force | Out-Null
$bk = "$raiz\backups\xbox_cloud_diagtrack\$ts"
$ok = $false

function Propriedades {
    Add-Type -AssemblyName System.Runtime.WindowsRuntime
    $asTask = ([System.WindowsRuntimeSystemExtensions].GetMethods() | Where-Object { $_.Name -eq 'AsTask' -and $_.GetParameters().Count -eq 1 -and $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncOperation`1' })[0]
    $null = [Windows.System.Profile.AnalyticsInfo, Windows.System.Profile, ContentType = WindowsRuntime]
    $keys = [System.Collections.Generic.List[string]]::new()
    'TriggeredFlightIds', 'FlightIds', 'TelemetryLevel', 'FlightRing' | ForEach-Object { $keys.Add($_) }
    $m = $asTask.MakeGenericMethod([System.Collections.Generic.IReadOnlyDictionary[string, string]])
    $task = $m.Invoke($null, @([Windows.System.Profile.AnalyticsInfo]::GetSystemPropertiesAsync($keys))); [void]$task.Wait(15000)
    $d = @{}; foreach ($kv in $task.Result) { $d[$kv.Key] = $kv.Value }
    foreach ($k in $keys) {
        if ($d.ContainsKey($k)) { $v = [string]$d[$k]; "  {0,-20} = '{1}' ({2} caracteres)" -f $k, $(if ($v.Length -gt 60) { $v.Substring(0, 60) + '...' } else { $v }), $v.Length }
        else { "  {0,-20} (AUSENTE)" -f $k }
    }
}

try {
    "Modo: $modo"
    $id = [Security.Principal.WindowsIdentity]::GetCurrent()
    $admin = (New-Object Security.Principal.WindowsPrincipal $id).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    "Usuario: $($id.Name) | Administrador: $admin"
    if (-not $DryRun -and -not $admin) { throw 'Precisa rodar como administrador.' }

    $c = Get-CimInstance Win32_Service -Filter "Name='DiagTrack'"
    "=== Antes ==="
    "DiagTrack: inicio $($c.StartMode), estado $($c.State)"
    Propriedades

    if ($DryRun) { '[DRYRUN] DiagTrack: inicio Automatico e iniciar' }
    else {
        New-Item -ItemType Directory -Force -Path $bk | Out-Null
        & reg.exe export 'HKLM\SYSTEM\CurrentControlSet\Services\DiagTrack' "$bk\DiagTrack.reg" /y | Out-Null
        if (-not (Test-Path "$bk\DiagTrack.reg")) { throw 'Backup do registro do DiagTrack falhou.' }
        [ordered]@{ Criado = (Get-Date).ToString('s'); StartMode = $c.StartMode; State = $c.State } | ConvertTo-Json | Out-File "$bk\estado_antes.json" -Encoding utf8
        "Backup em $bk"
        Set-Service -Name DiagTrack -StartupType Automatic
        Start-Service -Name DiagTrack
        Start-Sleep -Seconds 8
        $c2 = Get-CimInstance Win32_Service -Filter "Name='DiagTrack'"
        "=== Depois ==="
        "DiagTrack: inicio $($c2.StartMode), estado $($c2.State)"
        Propriedades
    }
    $ok = $true
} catch { "ERRO: $($_.Exception.Message)" }
if ($ok) { "`nFIM OK" } else { "`nFIM ERRO" }
Stop-Transcript | Out-Null
