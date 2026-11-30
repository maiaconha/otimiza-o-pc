# Le um CSV de sensores do HWiNFO e mostra media, minimo e maximo. SOMENTE LEITURA.
# Pode ler enquanto o HWiNFO ainda grava. -De e -Ate limitam o trecho, no formato HH:mm:ss.
# Cuidado: alguns nomes de sensor tem virgula ("+3,3V"), o que quebra o cabecalho em pedacos.
# O script junta esses pedacos e confere se o cabecalho tem o mesmo numero de colunas dos dados.
param(
    [Parameter(Mandatory = $true)][string]$Arquivo,
    [string]$De = '',
    [string]$Ate = '',
    [string]$Filtro = '°C|RPM|Relógio|Potência|PPT|Limit|Estrangulamento|Uso total|Uso máximo|Utilização de GPU|Ventilador|Vida restante|Falha|Aviso|Ocupação \(avg\)|Package C6|Tensão do núcleo|VID \(Effective\)|Memória física disponível|Memória dedicada|Uso de memória GPU|Atividade total|Erros',
    [switch]$Todos
)
$ok = $true
try {
    if (-not (Test-Path $Arquivo)) { throw "Arquivo nao encontrado: $Arquivo" }

    $fluxo = New-Object IO.FileStream($Arquivo, [IO.FileMode]::Open, [IO.FileAccess]::Read, [IO.FileShare]::ReadWrite)
    $leitor = New-Object IO.StreamReader($fluxo, [Text.Encoding]::Default)
    $linhas = $leitor.ReadToEnd() -split "`r?`n" | Where-Object { $_ }
    $leitor.Close(); $fluxo.Close()
    if ($linhas.Count -lt 3) { throw "CSV sem dados ($($linhas.Count) linhas)." }

    # Junta pedacos do cabecalho que vieram de nomes com virgula (ex.: "+3" + "3V (AVCC) [V]").
    $pedacos = $linhas[0].Split(',')
    $nomes = New-Object System.Collections.Generic.List[string]
    for ($i = 0; $i -lt $pedacos.Count; $i++) {
        $p = $pedacos[$i].Trim('"', ' ')
        if ($p -match '^[+-]?\d+$' -and ($i + 1) -lt $pedacos.Count -and $pedacos[$i + 1] -match '^\d') {
            $p = "$p,$($pedacos[$i + 1].Trim('"', ' '))"; $i++
        }
        $nomes.Add($p)
    }
    $colDados = $linhas[1].Split(',').Count
    "Colunas no cabecalho apos juntar: $($nomes.Count) | colunas nos dados: $colDados"
    if ($nomes.Count -ne $colDados) { throw "Cabecalho e dados continuam com numero de colunas diferente. Leitura abortada para nao misturar sensores." }

    $tsDe = if ($De) { [TimeSpan]::Parse($De) } else { $null }
    $tsAte = if ($Ate) { [TimeSpan]::Parse($Ate) } else { $null }

    $cult = [Globalization.CultureInfo]::InvariantCulture
    $colunas = @{}
    $simNao = @{}
    $usadas = 0; $primeira = ''; $ultima = ''
    for ($i = 1; $i -lt $linhas.Count; $i++) {
        $campos = $linhas[$i].Split(',')
        if ($campos.Count -ne $nomes.Count -or $campos[0] -notmatch '\d') { continue }
        # O HWiNFO grava a hora sem zero a esquerda (ex.: 14:3:1.647), entao a hora e lida por partes.
        $hora = $campos[1].Trim('"', ' ')
        $mh = [regex]::Match($hora, '^(\d{1,2}):(\d{1,2}):(\d{1,2})')
        if (-not $mh.Success) { continue }
        $t = New-Object TimeSpan ([int]$mh.Groups[1].Value), ([int]$mh.Groups[2].Value), ([int]$mh.Groups[3].Value)
        if ($tsDe -and $tsAte -and $tsAte -lt $tsDe) {
            # Janela que passa da meia-noite (ex.: 23:25 ate 00:53).
            if ($t -lt $tsDe -and $t -gt $tsAte) { continue }
        } else {
            if ($tsDe -and $t -lt $tsDe) { continue }
            if ($tsAte -and $t -gt $tsAte) { continue }
        }
        $usadas++
        if (-not $primeira) { $primeira = $hora }
        $ultima = $hora
        for ($c = 2; $c -lt $campos.Count; $c++) {
            $bruto = $campos[$c].Trim('"', ' ')
            if ($bruto -match '^(Yes|No|Sim|Não)$') {
                if (-not $simNao.ContainsKey($c)) { $simNao[$c] = 0 }
                if ($bruto -match '^(Yes|Sim)$') { $simNao[$c]++ }
                continue
            }
            $v = 0.0
            if ([double]::TryParse($bruto, [Globalization.NumberStyles]::Float, $cult, [ref]$v)) {
                if (-not $colunas.ContainsKey($c)) { $colunas[$c] = New-Object System.Collections.Generic.List[double] }
                $colunas[$c].Add($v)
            }
        }
    }
    "Leituras usadas: $usadas | De $primeira ate $ultima"

    $tabela = foreach ($c in ($colunas.Keys | Sort-Object)) {
        $nome = $nomes[$c]
        if (-not $Todos -and $nome -notmatch $Filtro) { continue }
        $m = $colunas[$c] | Measure-Object -Average -Minimum -Maximum
        [pscustomobject]@{ Col = $c; Sensor = $nome; Media = [math]::Round($m.Average, 1); Min = [math]::Round($m.Minimum, 1); Max = [math]::Round($m.Maximum, 1) }
    }
    $tabela | Format-Table -AutoSize | Out-String -Width 160
    "Sensores Sim/Nao (quantas leituras deram Sim):"
    foreach ($c in ($simNao.Keys | Sort-Object)) { "  {0}: {1} de {2}" -f $nomes[$c], $simNao[$c], $usadas }
} catch {
    $ok = $false
    "ERRO: $($_.Exception.Message)"
}
if ($ok) { "FIM OK" } else { "FIM ERRO" }
