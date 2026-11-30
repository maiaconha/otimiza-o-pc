# Captura uma sessao inteira de jogo normal. NAO ALTERA NADA. Precisa de administrador (ETW do PresentMon).
# Abre o HWiNFO (se nao estiver aberto), espera o Fortnite, grava PresentMon ate o jogo fechar
# e contadores do Windows a cada 2 s (inclui CPU por processo acima de 1%).
param([string]$Rotulo = 'JOGO_DEPOIS', [switch]$SemHWiNFO)
$raiz = 'C:\OtimizacaoPC'
$ts = Get-Date -Format 'yyyyMMdd_HHmmss'
Start-Transcript -Path "$raiz\logs\sessao_${Rotulo}_$ts.log" -Force | Out-Null
$ok = $true
try {
    $jogo = 'FortniteClient-Win64-Shipping'
    $pm = "$raiz\ferramentas\presentmon\PresentMon-2.6.0-x64.exe"
    $hw = "$raiz\ferramentas\hwinfo\app\HWiNFO64.exe"
    if (-not $SemHWiNFO -and -not (Get-Process HWiNFO64 -ErrorAction SilentlyContinue)) { Start-Process $hw -WorkingDirectory (Split-Path $hw); "HWiNFO aberto. Clique em 'Inicio do registro' e salve como medicoes\hwinfo_sessao_DEPOIS.csv" }
    "Aguardando o Fortnite (ate 60 min)..."
    $limite = (Get-Date).AddMinutes(60)
    while (-not (Get-Process $jogo -ErrorAction SilentlyContinue)) { if ((Get-Date) -gt $limite) { throw 'O Fortnite nao abriu em 60 min.' }; Start-Sleep 3 }
    "Fortnite detectado as $(Get-Date -Format HH:mm:ss)."
    $csvPm = "$raiz\medicoes\sessao_${Rotulo}_${ts}_presentmon.csv"
    $p = Start-Process $pm -ArgumentList @('--process_name', "$jogo.exe", '--output_file', $csvPm, '--terminate_on_proc_exit', '--no_console_stats', '--session_name', 'OtimizacaoPC', '--stop_existing_session') -WindowStyle Hidden -PassThru
    $csvCt = "$raiz\medicoes\sessao_${Rotulo}_${ts}_contadores.csv"
    $cult = [Globalization.CultureInfo]::InvariantCulture
    [IO.File]::WriteAllText($csvCt, "Hora;Caminho;Valor`r`n", (New-Object Text.UTF8Encoding $true))
    $cont = @('\Processor(*)\% Processor Time', '\Processor(_Total)\% Privileged Time', '\Processor(_Total)\% DPC Time',
        '\Informações do Processador(_Total)\% de Desempenho do Processador', '\Memory\Available MBytes', '\Memory\Pages/sec',
        '\Paging File(_Total)\% Usage', '\PhysicalDisk(*)\% Idle Time', '\PhysicalDisk(*)\Avg. Disk sec/Transfer',
        '\GPU Engine(*engtype_3D)\Utilization Percentage', '\GPU Adapter Memory(*)\Dedicated Usage', '\Process(*)\% Processor Time')
    while (Get-Process $jogo -ErrorAction SilentlyContinue) {
        $am = Get-Counter -Counter $cont -SampleInterval 2 -MaxSamples 15 -ErrorAction SilentlyContinue
        $sb = New-Object Text.StringBuilder
        foreach ($a in $am) {
            $h = $a.Timestamp.ToString('HH:mm:ss')
            foreach ($c in $a.CounterSamples) {
                $cam = $c.Path -replace '^\\\\[^\\]+', ''
                if ($cam -like '\process(*' -and ($c.CookedValue -lt 1 -or $c.InstanceName -in '_total', 'idle')) { continue }
                [void]$sb.AppendLine("$h;$cam;" + $c.CookedValue.ToString('0.###', $cult))
            }
        }
        [IO.File]::AppendAllText($csvCt, $sb.ToString())
    }
    "Fortnite fechou as $(Get-Date -Format HH:mm:ss)."
    # Em 09/11 o --terminate_on_proc_exit nao funcionou (o PresentMon ficou aberto e travou o CSV).
    # Entao, se ele nao sair em 15 s, encerra a sessao ETW pelo proprio PresentMon (fecha o CSV direito).
    if (-not $p.WaitForExit(15000)) {
        "PresentMon nao terminou sozinho. Encerrando a sessao ETW 'OtimizacaoPC'..."
        & $pm --terminate_existing_session --session_name OtimizacaoPC | Out-Null
        if (-not $p.WaitForExit(15000)) { "AVISO: PresentMon ainda aberto (Id $($p.Id))." }
    }
    if (Test-Path $csvPm) { "PresentMon: $([math]::Round((Get-Item $csvPm).Length / 1MB, 1)) MB" } else { $ok = $false; 'ERRO: CSV do PresentMon nao foi criado.' }
    "Contadores: $([math]::Round((Get-Item $csvCt).Length / 1MB, 1)) MB"
} catch { $ok = $false; "ERRO: $($_.Exception.Message)" }
if ($ok) { "`nFIM OK" } else { "`nFIM ERRO" }
Stop-Transcript | Out-Null
