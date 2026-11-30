# Mede o Windows parado. SOMENTE LEITURA. Reutilizavel: rode antes e depois de cada etapa, trocando o -Rotulo.
param([string]$Rotulo = 'ANTES', [int]$EsperaInicial = 20)
$ts = Get-Date -Format 'yyyyMMdd_HHmmss'
Start-Transcript -Path "C:\OtimizacaoPC\logs\medir_parado_${Rotulo}_$ts.log" -Force | Out-Null
$ok = $true
try {
    Start-Sleep -Seconds $EsperaInicial
    $nucleos = (Get-CimInstance Win32_ComputerSystem).NumberOfLogicalProcessors

    # Neste Windows os contadores principais estao em ingles; so "Informações do Processador" esta em portugues.
    $caminhos = @(
        '\Processor(_Total)\% Processor Time',
        '\Processor(_Total)\% Privileged Time',
        '\Processor(_Total)\% DPC Time',
        '\Processor(_Total)\% Interrupt Time',
        '\Informações do Processador(_Total)\% de Desempenho do Processador',
        '\Informações do Processador(_Total)\Frequência do Processador',
        '\Memory\Available MBytes',
        '\Memory\Pages/sec',
        '\Memory\% Committed Bytes In Use',
        '\Paging File(_Total)\% Usage',
        '\PhysicalDisk(*)\% Idle Time',
        '\PhysicalDisk(*)\Current Disk Queue Length',
        '\System\Processes',
        '\System\Threads'
    )
    $amostras = Get-Counter -Counter $caminhos -SampleInterval 5 -MaxSamples 12 -ErrorAction SilentlyContinue
    $medias = @{}
    foreach ($a in $amostras) {
        foreach ($c in $a.CounterSamples) {
            $chave = ($c.Path -replace '^\\\\[^\\]+', '')
            if (-not $medias.ContainsKey($chave)) { $medias[$chave] = New-Object System.Collections.Generic.List[double] }
            $medias[$chave].Add($c.CookedValue)
        }
    }
    $resumo = [ordered]@{}
    foreach ($k in ($medias.Keys | Sort-Object)) {
        $m = $medias[$k] | Measure-Object -Average -Maximum
        $resumo[$k] = @{ media = [math]::Round($m.Average, 2); maximo = [math]::Round($m.Maximum, 2) }
    }
    "=== CONTADORES: media e maximo em 60 s ==="
    foreach ($k in $resumo.Keys) { "{0,-75} media {1,10} | max {2,10}" -f $k, $resumo[$k].media, $resumo[$k].maximo }

    "`n=== TOP CPU POR PROGRAMA: media em 60 s, em % da CPU inteira ==="
    $proc = Get-Counter -Counter '\Process(*)\% Processor Time' -SampleInterval 30 -MaxSamples 2 -ErrorAction SilentlyContinue
    $porNome = @{}
    foreach ($a in $proc) {
        foreach ($c in $a.CounterSamples) {
            $nome = $c.InstanceName -replace '#\d+$', ''
            if ($nome -in '_total', 'idle') { continue }
            if (-not $porNome.ContainsKey($nome)) { $porNome[$nome] = 0.0 }
            $porNome[$nome] += $c.CookedValue
        }
    }
    $topCpu = $porNome.GetEnumerator() | ForEach-Object { [pscustomobject]@{ Programa = $_.Key; CpuPct = [math]::Round($_.Value / 2 / $nucleos, 2) } } | Sort-Object CpuPct -Descending | Select-Object -First 15
    $topCpu | Format-Table -AutoSize | Out-String

    "=== TOP RAM POR PROGRAMA: soma das instancias ==="
    $todos = Get-Process
    $topRam = $todos | Group-Object ProcessName | ForEach-Object {
        [pscustomobject]@{
            Programa   = $_.Name
            Instancias = $_.Count
            RamMB      = [math]::Round(($_.Group | Measure-Object WorkingSet64 -Sum).Sum / 1MB)
            PrivadoMB  = [math]::Round(($_.Group | Measure-Object PrivateMemorySize64 -Sum).Sum / 1MB)
        }
    } | Sort-Object RamMB -Descending | Select-Object -First 15
    $topRam | Format-Table -AutoSize | Out-String

    "=== GERAL ==="
    $os = Get-CimInstance Win32_OperatingSystem
    $totalMB = [math]::Round($os.TotalVisibleMemorySize / 1024)
    $livreMB = [math]::Round($os.FreePhysicalMemory / 1024)
    $disponivelMB = $resumo['\memory\available mbytes'].media
    "RAM total: $totalMB MB | Livre de verdade: $livreMB MB | Disponivel (media): $disponivelMB MB"
    "Ligado ha: $([math]::Round(((Get-Date) - $os.LastBootUpTime).TotalHours, 1)) horas"
    "Processos agora: $($todos.Count) | Identificadores (handles): $(($todos | Measure-Object Handles -Sum).Sum)"
    $discos = Get-CimInstance Win32_LogicalDisk -Filter 'DriveType=3' | ForEach-Object { [pscustomobject]@{ Letra = $_.DeviceID; LivreGB = [math]::Round($_.FreeSpace / 1GB, 1); TotalGB = [math]::Round($_.Size / 1GB, 1) } }
    $discos | Format-Table -AutoSize | Out-String

    "=== GPU: amostra unica ==="
    $gpu = Get-Counter -Counter '\GPU Engine(*)\Utilization Percentage' -SampleInterval 3 -MaxSamples 1 -ErrorAction SilentlyContinue
    $motores = @{}
    foreach ($c in $gpu.CounterSamples) {
        if ($c.InstanceName -match 'engtype_(\w+)') {
            $tipo = $Matches[1]
            if (-not $motores.ContainsKey($tipo)) { $motores[$tipo] = 0.0 }
            $motores[$tipo] += $c.CookedValue
        }
    }
    foreach ($k in ($motores.Keys | Sort-Object)) { "Motor {0}: {1:N1}%" -f $k, $motores[$k] }
    $vram = Get-Counter -Counter '\GPU Adapter Memory(*)\Dedicated Usage' -ErrorAction SilentlyContinue
    foreach ($c in $vram.CounterSamples) { if ($c.CookedValue -gt 0) { "VRAM em uso ($($c.InstanceName)): {0:N0} MB" -f ($c.CookedValue / 1MB) } }

    "`nTemperatura: nao medida. O WMI nao mostra a CPU real neste tipo de PC; depende de HWiNFO ou Ryzen Master, com aprovacao."

    $saida = [ordered]@{
        rotulo      = $Rotulo
        quando      = (Get-Date).ToString('s')
        contadores  = $resumo
        topCpu      = $topCpu
        topRam      = $topRam
        ramTotalMB  = $totalMB
        ramLivreMB  = $livreMB
        processos   = $todos.Count
        discos      = $discos
    }
    $saida | ConvertTo-Json -Depth 5 | Out-File "C:\OtimizacaoPC\medicoes\parado_${Rotulo}_$ts.json" -Encoding utf8
    "Medicao salva em medicoes\parado_${Rotulo}_$ts.json"
} catch {
    $ok = $false
    "ERRO: $($_.Exception.Message)"
}
if ($ok) { "`nFIM OK" } else { "`nFIM ERRO" }
Stop-Transcript | Out-Null
