# Greenlight 2.4.2: o mouse e enviado ao jogo multiplicado por 10 (X: movementX*10), rapido demais.
# Troca o 10 por -Fator (1 a 9) no app.asar, mantendo o mesmo tamanho de arquivo (asar sem validacao de integridade nesta versao).
# Backup do original em backups\greenlight. Desfazer: -Reverter. Greenlight precisa estar FECHADO. Rodar como administrador.
param([ValidateRange(1,9)][int]$Fator = 3, [switch]$DryRun, [switch]$Reverter)
$ts = Get-Date -Format 'yyyyMMdd_HHmmss'
Start-Transcript -Path "C:\OtimizacaoPC\logs\greenlight_mouse_$ts.log" -Force | Out-Null
$asar = 'C:\Program Files\Greenlight\resources\app.asar'
$bkpDir = 'C:\OtimizacaoPC\backups\greenlight'; $bkp = Join-Path $bkpDir 'app.asar.original'
try {
    if (Get-Process Greenlight -ErrorAction SilentlyContinue) { throw 'Feche o Greenlight antes.' }
    if ($Reverter) {
        if (-not (Test-Path $bkp)) { throw "Sem backup em $bkp" }
        if (-not $DryRun) { Copy-Item $bkp $asar -Force }
        "Original restaurado de $bkp"; "FIM OK"; return
    }
    $enc = [Text.Encoding]::GetEncoding(28591)   # 1 byte = 1 caractere, preserva o arquivo
    $bytes = [IO.File]::ReadAllBytes($asar); $s = $enc.GetString($bytes); $tam = $s.Length
    $f = "$Fator"
    $trocas = [ordered]@{}
    foreach ($eixo in 'X', 'Y') {
        $v = "this._mouseState$eixo"
        $trocas["$v * 10"] = "$v *  $f"
        $trocas["$v*10"] = "$v* $f"
        $trocas["10*$v"] = " $f*$v"
        # versoes ja alteradas por este script (para trocar o fator de novo)
        foreach ($d in 1..9) { $trocas["$v *  $d"] = "$v *  $f"; $trocas["$v* $d"] = "$v* $f"; $trocas[" $d*$v"] = " $f*$v" }
    }
    # Fluidez: o loop de entrada so enviava quando havia video/controle na fila (mouse esperava -> engasgo)
    # e rodava a cada 16 ms. Agora envia tambem quando so ha mouse, a cada 8 ms. Mesmo tamanho de texto.
    $condVelha = '0!==e.length||0!==t.length||0!==n.length'
    $condNova = 'e.length+t.length+n.length+i.length>0'
    $condNova = $condNova + (' ' * ($condVelha.Length - $condNova.Length))
    $trocas["if($condVelha){this._inputSequenceNum++"] = "if($condNova){this._inputSequenceNum++"
    $trocas['this.send(o.toBuffer())}}),16)}mergeState'] = 'this.send(o.toBuffer())}}),8 )}mergeState'
    $trocas['this.send(l.toBuffer())}},16)}mergeState'] = 'this.send(l.toBuffer())}},8 )}mergeState'
    $total = 0
    foreach ($k in $trocas.Keys) {
        if ($k -eq $trocas[$k]) { continue }
        $n = ([regex]::Matches($s, [regex]::Escape($k))).Count
        if ($n) { "  '$k' -> '$($trocas[$k])' : $n"; $s = $s.Replace($k, $trocas[$k]); $total += $n }
    }
    if ($s.Length -ne $tam) { throw "Tamanho mudou ($tam -> $($s.Length)); nada gravado." }
    "Trocas: $total (esperado 16 na primeira vez)"
    if ($total -eq 0) { "Nada a trocar (ja esta com fator $Fator?)"; "FIM OK"; return }
    if ($DryRun) { "SIMULACAO: nada gravado"; "FIM OK"; return }
    New-Item -ItemType Directory -Force $bkpDir | Out-Null
    if (-not (Test-Path $bkp)) { Copy-Item $asar $bkp; "Backup: $bkp" } else { "Backup ja existia: $bkp" }
    [IO.File]::WriteAllBytes($asar, $enc.GetBytes($s))
    $chk = $enc.GetString([IO.File]::ReadAllBytes($asar))
    "Conferido: fator $Fator presente " + ($chk.Contains("X: $f*this._mouseStateX") -or $chk.Contains(" $f*this._mouseStateX"))
    "FIM OK"
} catch { "ERRO: $($_.Exception.Message)"; "FIM ERRO" } finally { Stop-Transcript | Out-Null }
