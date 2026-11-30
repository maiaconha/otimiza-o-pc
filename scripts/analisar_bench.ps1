# Analisa as capturas do benchmark. SOMENTE LEITURA: le os CSVs e grava um resumo em JSON na mesma pasta.
param(
    [string]$Rotulo = 'ANTES',
    [string]$Pasta = 'C:\OtimizacaoPC\medicoes'
)
$ok = $true
$cult = [Globalization.CultureInfo]::InvariantCulture

function Numero($v) {
    $d = 0.0
    if ([double]::TryParse([string]$v, [Globalization.NumberStyles]::Float, $cult, [ref]$d)) { return $d }
    return $null
}

function Primeira-Coluna($Linha, [string[]]$Nomes) {
    $existentes = $Linha.PSObject.Properties.Name
    foreach ($n in $Nomes) { if ($existentes -contains $n) { return $n } }
    return $null
}

function Coluna-Media($Linhas, [string]$Coluna) {
    if (-not $Coluna) { return $null }
    $vals = foreach ($l in $Linhas) { $x = Numero $l.$Coluna; if ($null -ne $x) { $x } }
    if (-not $vals) { return $null }
    return ($vals | Measure-Object -Average).Average
}

try {
    $resultados = New-Object System.Collections.Generic.List[object]
    $arquivos = Get-ChildItem $Pasta -Filter "bench_${Rotulo}_r*_presentmon.csv" | Sort-Object Name
    if (-not $arquivos) { throw "Nenhuma captura bench_${Rotulo}_r*_presentmon.csv em $Pasta" }

    foreach ($arq in $arquivos) {
        $rodada = [regex]::Match($arq.Name, '_r(\d+)_').Groups[1].Value
        $linhas = @(Import-Csv $arq.FullName)
        if ($linhas.Count -eq 0) { "Rodada ${rodada}: CSV vazio."; $ok = $false; continue }

        $colFrame = Primeira-Coluna $linhas[0] @('FrameTime', 'MsBetweenPresents', 'msBetweenPresents')
        if (-not $colFrame) { throw "Coluna de frametime nao encontrada. Colunas: $($linhas[0].PSObject.Properties.Name -join ', ')" }
        $colCpu = Primeira-Coluna $linhas[0] @('CPUBusy', 'MsCPUBusy')
        $colGpu = Primeira-Coluna $linhas[0] @('GPUBusy', 'MsGPUBusy')

        $ft = @(foreach ($l in $linhas) { $x = Numero $l.$colFrame; if ($null -ne $x -and $x -gt 0) { $x } })
        $ordem = [double[]]($ft | Sort-Object)
        $n = $ordem.Count
        $soma = ($ordem | Measure-Object -Sum).Sum
        $qtd1 = [math]::Max(1, [int][math]::Ceiling($n * 0.01))
        $qtd01 = [math]::Max(1, [int][math]::Ceiling($n * 0.001))
        $pior1 = ($ordem[($n - $qtd1)..($n - 1)] | Measure-Object -Average).Average
        $pior01 = ($ordem[($n - $qtd01)..($n - 1)] | Measure-Object -Average).Average
        $mediana = $ordem[[int]($n / 2)]

        $r = [ordered]@{
            rodada         = [int]$rodada
            quadros        = $n
            duracaoS       = [math]::Round($soma / 1000, 1)
            fpsMedio       = [math]::Round(1000 * $n / $soma, 1)
            low1pct        = [math]::Round(1000 / $pior1, 1)
            low01pct       = [math]::Round(1000 / $pior01, 1)
            frametimeMedMs = [math]::Round($mediana, 2)
            frametimeP99Ms = [math]::Round($ordem[[int]($n * 0.99)], 2)
            acima33ms      = @($ordem | Where-Object { $_ -gt 33.3 }).Count
            acima50ms      = @($ordem | Where-Object { $_ -gt 50 }).Count
            acima100ms     = @($ordem | Where-Object { $_ -gt 100 }).Count
            pm_cpuBusyMs   = $null
            pm_gpuBusyMs   = $null
        }
        $m = Coluna-Media $linhas $colCpu; if ($null -ne $m) { $r.pm_cpuBusyMs = [math]::Round($m, 2) }
        $m = Coluna-Media $linhas $colGpu; if ($null -ne $m) { $r.pm_gpuBusyMs = [math]::Round($m, 2) }

        $csvCt = Join-Path $Pasta "bench_${Rotulo}_r${rodada}_contadores.csv"
        if (Test-Path $csvCt) {
            $ct = @(Import-Csv $csvCt -Delimiter ';' -Encoding UTF8)
            foreach ($c in $ct) { $c.Valor = [double]::Parse($c.Valor, $cult) }

            $logicos = $ct | Where-Object { $_.Caminho -match '^\\processor\((\d+)\)\\% processor time$' } | Group-Object Caminho | ForEach-Object {
                [pscustomobject]@{ Nome = ([regex]::Match($_.Name, '\((\d+)\)').Groups[1].Value); Media = ($_.Group | Measure-Object Valor -Average).Average; Max = ($_.Group | Measure-Object Valor -Maximum).Maximum }
            } | Sort-Object Media -Descending
            $r.cpuPorThread = @($logicos | ForEach-Object { '{0}:{1:N0}%' -f $_.Nome, $_.Media }) -join ' '
            if ($logicos) {
                $r.threadMaisCheiaPct = [math]::Round(@($logicos)[0].Media, 1)
                $r.threadPicoPct = [math]::Round((@($logicos) | Measure-Object Max -Maximum).Maximum, 1)
            }

            function Media-Max([string]$Regex) {
                $g = @($ct | Where-Object { $_.Caminho -match $Regex })
                if (-not $g) { return $null }
                $m2 = $g | Measure-Object Valor -Average -Maximum -Minimum
                return [pscustomobject]@{ Media = $m2.Average; Max = $m2.Maximum; Min = $m2.Minimum }
            }

            $x = Media-Max '^\\processor\(_total\)\\% processor time$'; if ($x) { $r.cpuTotalPct = [math]::Round($x.Media, 1) }
            $x = Media-Max '^\\processor\(_total\)\\% privileged time$'; if ($x) { $r.kernelPct = [math]::Round($x.Media, 1) }
            $x = Media-Max '^\\processor\(_total\)\\% dpc time$'; if ($x) { $r.dpcPct = [math]::Round($x.Media, 2) }
            $x = Media-Max 'de desempenho do processador$'; if ($x) { $r.clockPctDoBase = [math]::Round($x.Media, 1) }
            $x = Media-Max '^\\memory\\available mbytes$'; if ($x) { $r.ramDisponivelMinMB = [math]::Round($x.Min) }
            $x = Media-Max '^\\memory\\pages/sec$'; if ($x) { $r.paginasSegMedia = [math]::Round($x.Media); $r.paginasSegPico = [math]::Round($x.Max) }
            $x = Media-Max '^\\paging file\(_total\)\\% usage$'; if ($x) { $r.paginacaoPicoPct = [math]::Round($x.Max, 1) }
            $x = Media-Max '^\\physicaldisk\(0[^)]*\)\\% idle time$'; if ($x) { $r.discoC_ocupadoMedioPct = [math]::Round(100 - $x.Media, 1); $r.discoC_ocupadoPicoPct = [math]::Round(100 - $x.Min, 1) }
            $x = Media-Max '^\\physicaldisk\(1[^)]*\)\\% idle time$'; if ($x) { $r.discoD_ocupadoMedioPct = [math]::Round(100 - $x.Media, 1); $r.discoD_ocupadoPicoPct = [math]::Round(100 - $x.Min, 1) }
            $x = Media-Max '^\\physicaldisk\(0[^)]*\)\\avg\. disk sec/transfer$'; if ($x) { $r.discoC_latenciaPicoMs = [math]::Round($x.Max * 1000, 1) }
            $x = Media-Max '^\\physicaldisk\(1[^)]*\)\\avg\. disk sec/transfer$'; if ($x) { $r.discoD_latenciaPicoMs = [math]::Round($x.Max * 1000, 1) }

            # GPU: soma dos processos em cada instante, limitada a 100%.
            $gpuPorHora = @($ct | Where-Object { $_.Caminho -like '\gpu engine(*' } | Group-Object Hora | ForEach-Object { [math]::Min(100, ($_.Group | Measure-Object Valor -Sum).Sum) })
            if ($gpuPorHora) {
                $r.gpuMediaPct = [math]::Round(($gpuPorHora | Measure-Object -Average).Average, 1)
                $r.gpuPicoPct = [math]::Round(($gpuPorHora | Measure-Object -Maximum).Maximum, 1)
                $r.gpuTempoAcima95Pct = [math]::Round(100 * @($gpuPorHora | Where-Object { $_ -ge 95 }).Count / $gpuPorHora.Count, 1)
            }
            $vramPorHora = @($ct | Where-Object { $_.Caminho -like '\gpu adapter memory(*' } | Group-Object Hora | ForEach-Object { ($_.Group | Measure-Object Valor -Sum).Sum / 1MB })
            if ($vramPorHora) { $r.vramPicoMB = [math]::Round(($vramPorHora | Measure-Object -Maximum).Maximum) }

            $x = Media-Max '^\\process\([^)]*\)\\% processor time$'; if ($x) { $r.jogoCpuPctDe1Thread = [math]::Round($x.Media, 0) }
            $x = Media-Max '^\\process\([^)]*\)\\working set$'; if ($x) { $r.jogoRamPicoMB = [math]::Round($x.Max / 1MB) }
        }
        $resultados.Add($r)
    }

    "=== RESULTADO POR RODADA: $Rotulo ==="
    foreach ($r in $resultados) { "`n--- Rodada $($r.rodada) ---"; foreach ($k in $r.Keys) { if ($k -ne 'rodada' -and $null -ne $r[$k]) { "{0,-26} {1}" -f $k, $r[$k] } } }

    "`n=== MEDIA DAS RODADAS ==="
    foreach ($k in 'fpsMedio', 'low1pct', 'low01pct', 'frametimeP99Ms', 'acima33ms', 'acima50ms', 'acima100ms', 'pm_cpuBusyMs', 'pm_gpuBusyMs', 'cpuTotalPct', 'threadMaisCheiaPct', 'gpuMediaPct', 'gpuTempoAcima95Pct', 'vramPicoMB', 'ramDisponivelMinMB', 'paginasSegMedia', 'discoC_ocupadoMedioPct', 'discoD_ocupadoMedioPct') {
        $v = @($resultados | ForEach-Object { $_[$k] } | Where-Object { $null -ne $_ })
        if ($v) { "{0,-26} {1:N1}" -f $k, ($v | Measure-Object -Average).Average }
    }
    $resultados.ToArray() | ConvertTo-Json -Depth 4 | Out-File (Join-Path $Pasta "resumo_bench_$Rotulo.json") -Encoding utf8
    "`nResumo salvo em resumo_bench_$Rotulo.json"
} catch {
    $ok = $false
    "ERRO: $($_.Exception.Message)"
}
if ($ok) { "`nFIM OK" } else { "`nFIM ERRO" }
