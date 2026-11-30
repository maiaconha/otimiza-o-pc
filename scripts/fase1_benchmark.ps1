# FASE 1 e FASE 5 - captura do benchmark do Fortnite. NAO ALTERA NADA no sistema nem no jogo.
# PresentMon usa ETW (passivo, nao injeta). Os demais dados sao contadores do Windows, uma amostra a cada 2 s.
# A tecla e so consultada (GetAsyncKeyState), sem hook. Precisa de administrador por causa do ETW.
param(
    [string]$Rotulo = 'ANTES',
    [int]$Rodadas = 3,
    [int]$Segundos = 90,
    [string]$PastaSaida = 'C:\OtimizacaoPC\medicoes',
    [switch]$Teste    # Sem PresentMon e sem esperar o jogo, so para conferir o script.
)
$raiz = 'C:\OtimizacaoPC'
$ts = Get-Date -Format 'yyyyMMdd_HHmmss'
Start-Transcript -Path "$raiz\logs\benchmark_${Rotulo}_$ts.log" -Force | Out-Null
$ok = $true

function Salvar-Amostras($Amostras, [string]$Arquivo) {
    $cult = [Globalization.CultureInfo]::InvariantCulture
    $linhas = New-Object System.Collections.Generic.List[string]
    $linhas.Add('Hora;Caminho;Valor')
    foreach ($a in $Amostras) {
        $h = $a.Timestamp.ToString('HH:mm:ss')
        foreach ($c in $a.CounterSamples) {
            $p = ($c.Path -replace '^\\\\[^\\]+', '')
            $linhas.Add("$h;$p;" + $c.CookedValue.ToString('0.###', $cult))
        }
    }
    [IO.File]::WriteAllLines($Arquivo, $linhas, (New-Object Text.UTF8Encoding $true))
}

function Avisar([int]$Vezes, [int]$Hz) {
    for ($i = 0; $i -lt $Vezes; $i++) { try { [console]::Beep($Hz, 250) } catch { }; Start-Sleep -Milliseconds 120 }
}

try {
    $pm = "$raiz\ferramentas\presentmon\PresentMon-2.6.0-x64.exe"
    $jogo = 'FortniteClient-Win64-Shipping'
    if (-not $Teste) {
        if (-not (Test-Path $pm)) { throw "PresentMon nao encontrado em $pm" }
        $id = [Security.Principal.WindowsIdentity]::GetCurrent()
        if (-not (New-Object Security.Principal.WindowsPrincipal $id).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) { throw 'Precisa rodar como administrador (ETW).' }
    }

    Add-Type -Namespace Otim -Name Tecla -MemberDefinition '[DllImport("user32.dll")] public static extern short GetAsyncKeyState(int vKey);'
    $vkScroll = 0x91; $vkF10 = 0x79

    $contadores = @(
        '\Processor(*)\% Processor Time',
        '\Processor(_Total)\% Privileged Time',
        '\Processor(_Total)\% DPC Time',
        '\Informações do Processador(_Total)\% de Desempenho do Processador',
        '\Memory\Available MBytes',
        '\Memory\Pages/sec',
        '\Paging File(_Total)\% Usage',
        '\PhysicalDisk(*)\% Idle Time',
        '\PhysicalDisk(*)\Avg. Disk sec/Transfer',
        '\GPU Engine(*engtype_3D)\Utilization Percentage',
        '\GPU Adapter Memory(*)\Dedicated Usage',
        "\Process($jogo)\% Processor Time",
        "\Process($jogo)\Working Set"
    )
    $amostrasPorRodada = [math]::Max(1, [int][math]::Floor($Segundos / 2))

    if (-not $Teste) {
        "Aguardando o Fortnite abrir..."
        while (-not (Get-Process -Name $jogo -ErrorAction SilentlyContinue)) { Start-Sleep -Seconds 2 }
        "Fortnite detectado."
    }

    for ($r = 1; $r -le $Rodadas; $r++) {
        $csvPm = Join-Path $PastaSaida "bench_${Rotulo}_r${r}_presentmon.csv"
        $csvCt = Join-Path $PastaSaida "bench_${Rotulo}_r${r}_contadores.csv"

        if (-not $Teste) {
            "Rodada $r de ${Rodadas}: posicione o replay no ponto de inicio e aperte Scroll Lock ou F10."
            [void][Otim.Tecla]::GetAsyncKeyState($vkScroll); [void][Otim.Tecla]::GetAsyncKeyState($vkF10)
            while ($true) {
                $a = [Otim.Tecla]::GetAsyncKeyState($vkScroll); $b = [Otim.Tecla]::GetAsyncKeyState($vkF10)
                if (($a -band 0x8000) -or ($b -band 0x8000)) { break }
                Start-Sleep -Milliseconds 100
            }
        }

        $inicio = Get-Date
        "Rodada ${r}: inicio as $($inicio.ToString('HH:mm:ss'))"
        Avisar 2 880

        $proc = $null
        if (-not $Teste) {
            $argumentos = @('--process_name', "$jogo.exe", '--output_file', $csvPm, '--timed', "$Segundos", '--terminate_after_timed', '--no_console_stats', '--session_name', 'OtimizacaoPC', '--stop_existing_session')
            $proc = Start-Process -FilePath $pm -ArgumentList $argumentos -WindowStyle Hidden -PassThru
        }

        $amostras = Get-Counter -Counter $contadores -SampleInterval 2 -MaxSamples $amostrasPorRodada -ErrorAction SilentlyContinue
        Salvar-Amostras $amostras $csvCt

        if ($proc) {
            if (-not $proc.WaitForExit(30000)) { "AVISO: PresentMon nao terminou no prazo." } else { "PresentMon terminou com codigo $($proc.ExitCode)." }
            if (Test-Path $csvPm) { "CSV do PresentMon: $([math]::Round((Get-Item $csvPm).Length / 1KB)) KB" } else { $ok = $false; "ERRO: CSV do PresentMon nao foi criado." }
        }
        Avisar 3 660
        "Rodada ${r}: fim. Amostras de contadores: $(@($amostras).Count)"
    }
} catch {
    $ok = $false
    "ERRO: $($_.Exception.Message)"
}
if ($ok) { "`nFIM OK" } else { "`nFIM ERRO" }
Stop-Transcript | Out-Null
