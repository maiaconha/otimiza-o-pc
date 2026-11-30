# Analisa uma captura de sessao_jogo.ps1 (PresentMon + contadores) e, se houver, o CSV do HWiNFO no mesmo horario.
# SOMENTE LEITURA. Uso: analisar_sessao.ps1 -Rotulo LIMPEZA [-HWiNFO medicoes\hwinfo_limpeza.CSV] [-Prefixo sessao_LIMPEZA_20261110_154605]
# "Jogo ativo" = janelas de 2 s em que a GPU 3D estava >= 50% ocupada (tira telas de carregamento e menus parados).
param(
    [Parameter(Mandatory = $true)][string]$Rotulo,
    [string]$Prefixo = '',
    [string]$HWiNFO = ''
)
$ok = $true
$raiz = 'C:\OtimizacaoPC'
$cult = [Globalization.CultureInfo]::InvariantCulture
$estilo = [Globalization.NumberStyles]::Float
try {
    if (-not $Prefixo) {
        $pm = Get-ChildItem "$raiz\medicoes" -Filter "sessao_${Rotulo}_*_presentmon.csv" | Sort-Object LastWriteTime | Select-Object -Last 1
        if (-not $pm) { throw "Nenhuma captura sessao_${Rotulo}_*_presentmon.csv" }
        $Prefixo = $pm.Name -replace '_presentmon\.csv$', ''
    }
    $csvPm = "$raiz\medicoes\${Prefixo}_presentmon.csv"
    $csvCt = "$raiz\medicoes\${Prefixo}_contadores.csv"
    $log = "$raiz\logs\$($Prefixo).log"
    if (-not (Test-Path $csvPm)) { throw "Falta $csvPm" }

    # Inicio do PresentMon = hora em que o script detectou o Fortnite (erro de 1-2 s).
    $data = [datetime]::ParseExact(($Prefixo -replace '^.*_(\d{8})_\d{6}$', '$1'), 'yyyyMMdd', $cult)
    $inicio = $null
    if (Test-Path $log) {
        $m = Select-String -Path $log -Pattern 'Fortnite detectado as (\d{2}:\d{2}:\d{2})' | Select-Object -First 1
        if ($m) { $inicio = $data.Add([TimeSpan]::Parse($m.Matches[0].Groups[1].Value)) }
    }
    if (-not $inicio) { $inicio = [datetime]::ParseExact(($Prefixo -replace '^.*_(\d{8}_\d{6})$', '$1'), 'yyyyMMdd_HHmmss', $cult) }

    # Janelas ativas pelos contadores (GPU 3D somada por amostra).
    $gpu = @{}; $cpuTot = @{}; $ramLivre = @{}
    if (Test-Path $csvCt) {
        $sr = New-Object IO.StreamReader($csvCt); [void]$sr.ReadLine()
        while (($l = $sr.ReadLine()) -ne $null) {
            $p = $l.Split(';'); if ($p.Count -lt 3) { continue }
            $v = 0.0; if (-not [double]::TryParse($p[2], $estilo, $cult, [ref]$v)) { continue }
            if ($p[1] -like '*engtype_3d*') { if ($gpu.ContainsKey($p[0])) { $gpu[$p[0]] += $v } else { $gpu[$p[0]] = $v } }
            elseif ($p[1] -eq '\processor(_total)\% processor time') { $cpuTot[$p[0]] = $v }
            elseif ($p[1] -eq '\memory\available mbytes') { $ramLivre[$p[0]] = $v }
        }
        $sr.Close()
    }
    $ativo = New-Object 'System.Collections.Generic.HashSet[int]'   # segundos desde meia-noite
    foreach ($k in $gpu.Keys) {
        if ($gpu[$k] -ge 50) { $s = [int][TimeSpan]::Parse($k).TotalSeconds; foreach ($d in -2..0) { [void]$ativo.Add($s + $d) } }
    }
    $usarFiltro = $ativo.Count -gt 0

    # Quadros do PresentMon.
    $sr = New-Object IO.StreamReader($csvPm); $h = $sr.ReadLine().Split(','); $ix = @{}; for ($i = 0; $i -lt $h.Count; $i++) { $ix[$h[$i]] = $i }
    $iT = $ix['TimeInMs']; $iB = $ix['MsBetweenPresents']; $iC = $ix['MsCPUBusy']; $iG = $ix['MsGPUBusy']
    $ft = New-Object 'System.Collections.Generic.List[double]'; $cpuB = New-Object 'System.Collections.Generic.List[double]'; $gpuB = New-Object 'System.Collections.Generic.List[double]'
    $trav100 = 0; $trav50 = 0; $travCpu = 0; $todos = 0; $gpuLimita = 0
    $seg0 = [int]$inicio.TimeOfDay.TotalSeconds
    while (($l = $sr.ReadLine()) -ne $null) {
        $d = $l.Split(','); $b = 0.0; $t = 0.0
        if (-not [double]::TryParse($d[$iB], $estilo, $cult, [ref]$b)) { continue }
        if ($b -le 0 -or $b -gt 1000) { continue }
        $todos++
        if ($usarFiltro) { [void][double]::TryParse($d[$iT], $estilo, $cult, [ref]$t); $s = ($seg0 + [int]($t / 1000)) % 86400; if (-not $ativo.Contains($s)) { continue } }
        $c = 0.0; $g = 0.0; [void][double]::TryParse($d[$iC], $estilo, $cult, [ref]$c); [void][double]::TryParse($d[$iG], $estilo, $cult, [ref]$g)
        $ft.Add($b); $cpuB.Add($c); $gpuB.Add($g)
        if ($g -ge 0.9 * $b) { $gpuLimita++ }
        if ($b -gt 50) { $trav50++ }
        if ($b -gt 100) { $trav100++; if ($c -ge $g) { $travCpu++ } }
    }
    $sr.Close()
    if ($ft.Count -lt 100) { throw "Poucos quadros em jogo ativo ($($ft.Count))." }
    $a = $ft.ToArray(); $somaMs = 0.0; foreach ($x in $a) { $somaMs += $x }; [Array]::Sort($a)
    $min = $somaMs / 60000; $horas = $somaMs / 3600000
    function Pct($arr, $p) { $arr[[math]::Min($arr.Count - 1, [int]($arr.Count * $p))] }
    $cA = $cpuB.ToArray(); [Array]::Sort($cA); $gA = $gpuB.ToArray(); [Array]::Sort($gA)
    $acima120 = ($a | Where-Object { $_ -le 8.334 }).Count
    $acima60 = ($a | Where-Object { $_ -le 16.667 }).Count
    $r = [ordered]@{
        Rotulo = $Rotulo; Captura = $Prefixo; InicioPresentMon = $inicio.ToString('yyyy-MM-dd HH:mm:ss')
        MinutosJogoAtivo = [math]::Round($min, 1); QuadrosAtivos = $a.Count; QuadrosTotais = $todos; FiltroJogoAtivo = $usarFiltro
        FPSMedio = [math]::Round($a.Count / ($somaMs / 1000), 1)
        FPS1Low = [math]::Round(1000 / (Pct $a 0.99), 1)
        FPS01Low = [math]::Round(1000 / (Pct $a 0.999), 1)
        FPSMediana = [math]::Round(1000 / (Pct $a 0.5), 1)
        PctQuadrosAte60FPSouMais = [math]::Round(100 * $acima60 / $a.Count, 1)
        PctQuadrosA120FPSouMais = [math]::Round(100 * $acima120 / $a.Count, 1)
        TravadasAcima50msPorHora = [math]::Round($trav50 / $horas, 1)
        TravadasAcima100msPorHora = [math]::Round($trav100 / $horas, 1)
        TravadasAcima100msPelaCPU = "$travCpu de $trav100"
        CPUOcupadaMedianaMs = [math]::Round((Pct $cA 0.5), 2); GPUOcupadaMedianaMs = [math]::Round((Pct $gA 0.5), 2)
        PctQuadrosLimitadosPelaGPU = [math]::Round(100 * $gpuLimita / $a.Count, 1)
    }
    if ($cpuTot.Count) { $r.CPUTotalMediaPct = [math]::Round(($cpuTot.Values | Measure-Object -Average).Average, 1) }
    if ($ramLivre.Count) { $r.RAMLivreMediaMB = [math]::Round(($ramLivre.Values | Measure-Object -Average).Average) }
    $r.GetEnumerator() | ForEach-Object { '{0,-30} {1}' -f $_.Key, $_.Value }
    "Fim estimado da sessao: $($inicio.AddMilliseconds($somaMs).ToString('HH:mm:ss')) (so jogo ativo somado: $([math]::Round($min,1)) min)"

    if ($HWiNFO -and (Test-Path $HWiNFO)) {
        $fim = $inicio.AddMinutes([math]::Max(5, ((Get-Item $csvPm).LastWriteTime - $inicio).TotalMinutes))
        "`n--- HWiNFO de $($inicio.ToString('HH:mm:ss')) a $($fim.ToString('HH:mm:ss')) ---"
        & "$raiz\scripts\ler_hwinfo.ps1" -Arquivo $HWiNFO -De $inicio.ToString('HH:mm:ss') -Ate $fim.ToString('HH:mm:ss') -Filtro 'CPU \(Tctl|Thermal Limit|Rel.{1,3}gios n.{1,3}cleo \(avg\)|Rel.{1,3}gios efetivos n.{1,3}cleo \(avg\)|CPU PPT \[|^GPU Clock|Diodo t.{1,3}rmico GPU|GPU Ventilador PWM|Utiliza.{1,4}o de GPU \[|Mem.{1,3}ria dedicada D3D|Uso de mem.{1,3}ria GPU|\+12V|Placa-m'
    }
    $r | ConvertTo-Json | Set-Content "$raiz\medicoes\resumo_$Prefixo.json" -Encoding UTF8
} catch { $ok = $false; "ERRO: $($_.Exception.Message)" }
if ($ok) { "`nFIM OK" } else { "`nFIM ERRO" }
