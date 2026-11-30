# Cruza os quadros lentos do PresentMon com os contadores do Windows no mesmo instante. SOMENTE LEITURA.
# Os contadores tem uma amostra a cada 2 s; cada quadro lento e ligado a amostra que cobre aquele instante.
param(
    [string]$Rotulo = 'ANTES',
    [string]$Pasta = 'C:\OtimizacaoPC\medicoes',
    [double]$LimiteMs = 33.3
)
$ok = $true
$cult = [Globalization.CultureInfo]::InvariantCulture
try {
    $todasLentas = 0; $comPaginacao = 0; $comDisco = 0
    $amostrasTotal = 0; $amostrasPagina = 0
    foreach ($arq in (Get-ChildItem $Pasta -Filter "bench_${Rotulo}_r*_presentmon.csv" | Sort-Object Name)) {
        $rodada = [regex]::Match($arq.Name, '_r(\d+)_').Groups[1].Value
        $quadros = @(Import-Csv $arq.FullName)
        $t0 = [double]::Parse($quadros[0].TimeInMs, $cult)

        $ct = @(Import-Csv (Join-Path $Pasta "bench_${Rotulo}_r${rodada}_contadores.csv") -Delimiter ';' -Encoding UTF8)
        $horas = @($ct | Select-Object -ExpandProperty Hora -Unique)
        $porHora = @{}
        foreach ($h in $horas) { $porHora[$h] = @{ pag = 0.0; discoC = 0.0; lat = 0.0; ram = 0.0 } }
        foreach ($c in $ct) {
            $v = [double]::Parse($c.Valor, $cult)
            if ($c.Caminho -eq '\memory\pages/sec') { $porHora[$c.Hora].pag = $v }
            elseif ($c.Caminho -match '^\\physicaldisk\(0[^)]*\)\\% idle time$') { $porHora[$c.Hora].discoC = 100 - $v }
            elseif ($c.Caminho -match '^\\physicaldisk\(0[^)]*\)\\avg\. disk sec/transfer$') { $porHora[$c.Hora].lat = $v * 1000 }
            elseif ($c.Caminho -eq '\memory\available mbytes') { $porHora[$c.Hora].ram = $v }
        }
        # A primeira amostra do Get-Counter cobre os 2 s iniciais; a amostra i cobre de 2i a 2(i+1) s.
        $lentos = foreach ($q in $quadros) {
            $ft = [double]::Parse($q.MsBetweenPresents, $cult)
            if ($ft -gt $LimiteMs) {
                $seg = ([double]::Parse($q.TimeInMs, $cult) - $t0) / 1000
                $i = [math]::Min($horas.Count - 1, [math]::Max(0, [int][math]::Floor($seg / 2)))
                $a = $porHora[$horas[$i]]
                [pscustomobject]@{ Rodada = $rodada; Segundo = [math]::Round($seg, 1); FrameMs = [math]::Round($ft, 1); PaginasSeg = [math]::Round($a.pag); DiscoC = [math]::Round($a.discoC); LatenciaMs = [math]::Round($a.lat); RamLivreMB = [math]::Round($a.ram) }
            }
        }
        "=== Rodada ${rodada}: quadros acima de $LimiteMs ms ==="
        $lentos | Format-Table -AutoSize | Out-String -Width 140
        foreach ($l in $lentos) {
            $todasLentas++
            if ($l.PaginasSeg -ge 5000) { $comPaginacao++ }
            if ($l.DiscoC -ge 50) { $comDisco++ }
        }
        foreach ($h in $horas) { $amostrasTotal++; if ($porHora[$h].pag -ge 5000) { $amostrasPagina++ } }
    }
    "=== RESUMO ==="
    "Quadros lentos: $todasLentas"
    "Caiu num trecho com paginacao alta (5.000 paginas/s ou mais): $comPaginacao"
    "Caiu num trecho com o SSD 50% ou mais ocupado: $comDisco"
    "Para comparar: trechos com paginacao alta sao $amostrasPagina de $amostrasTotal amostras ({0:N0}% do tempo)" -f (100 * $amostrasPagina / [math]::Max(1, $amostrasTotal))
} catch {
    $ok = $false
    "ERRO: $($_.Exception.Message)"
}
if ($ok) { "FIM OK" } else { "FIM ERRO" }
