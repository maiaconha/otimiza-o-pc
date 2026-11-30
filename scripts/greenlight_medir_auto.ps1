# Medicao automatica do Greenlight aberto pelo atalho "Greenlight (medir mouse)" (porta de debug 9333). So le.
# Espera (opcional) a versao -EsperarVersao instalada na copia C:\Dev\Greenlight, depois o app e o video do jogo; instala o medidor
# (greenlight_medir.js) e grava: qualidade a cada -IntervaloQualidade s (bitrate de pico) e suavidade/atraso por janela de -JanelaSuavidade s.
param([int]$EsperaMin = 60, [int]$Minutos = 5, [int]$IntervaloQualidade = 5, [int]$JanelaSuavidade = 30, [string]$EsperarVersao = '', [switch]$AB, [int]$FaseSeg = 60, [switch]$JaAberto)   # -JaAberto: aceita o Greenlight de medicao que ja estava aberto
$ts = Get-Date -Format 'yyyyMMdd_HHmmss'
$out = "C:\OtimizacaoPC\medicoes\greenlight_medicao_$ts.txt"
$cdp = 'C:\OtimizacaoPC\scripts\cdp_eval.py'; $js = 'C:\OtimizacaoPC\scripts\greenlight_medir.js'
function Log($t) { $l = "$(Get-Date -Format HH:mm:ss) $t"; Add-Content -Path $out -Value $l -Encoding UTF8; $l }
function Avaliar($expr) { (& python -I $cdp 9333 $expr 2>&1 | Out-String).Trim() }
$fim = (Get-Date).AddMinutes($EsperaMin)
$desde = Get-Date
if ($EsperarVersao) {
    Log "aguardando a versao $(Split-Path $EsperarVersao -Leaf) ser instalada (feche o Greenlight)"
    $h = (Get-FileHash $EsperarVersao).Hash
    while ((Get-Date) -lt $fim -and (Get-FileHash 'C:\Dev\Greenlight\resources\app.asar').Hash -ne $h) { Start-Sleep 5 }
    if ((Get-FileHash 'C:\Dev\Greenlight\resources\app.asar').Hash -ne $h) { Log 'a versao nao foi instalada no tempo; FIM ERRO'; exit 1 }
    $desde = Get-Date; Log 'versao instalada; aguardando o Greenlight de medicao abrir de novo'
}
$ok = $false
while ((Get-Date) -lt $fim) {
    $p = Get-CimInstance Win32_Process -Filter "Name='Greenlight.exe'" | Where-Object { $_.CommandLine -match 'remote-debugging-port=9333' -and ($JaAberto -or $_.CreationDate -gt $desde) }
    if ($p) { try { Invoke-RestMethod 'http://127.0.0.1:9333/json/version' -TimeoutSec 2 | Out-Null; $ok = $true; break } catch {} }
    Start-Sleep 5
}
if (-not $ok) { Log 'o Greenlight de medicao nao abriu no tempo; FIM ERRO'; exit 1 }
Log 'Greenlight de medicao aberto; aguardando o video do jogo'
$video = $false
while ((Get-Date) -lt $fim) { $r = Avaliar "(function(){var v=document.querySelector('video');return !!(v&&v.videoWidth>0&&!v.paused)})()"; if ($r -match 'true') { $video = $true; break }; Start-Sleep 5 }
if (-not $video) { Log 'nenhum video de jogo apareceu no tempo; FIM ERRO'; exit 1 }
Log ('medidor: ' + (Avaliar "@$js|instalar"))
Start-Sleep 3
Log ('qualidade (base): ' + (Avaliar "@$js|qualidade"))
Log ('zerar janela: ' + (Avaliar "@$js|ler_zerar").Substring(0, 20))
if ($AB) {
    # A/B: troca nitidez (F10) e video suave (F9) por teclas simuladas na pagina (so os atalhos do Greenlight, nao chegam ao jogo) e mede cada fase
    $estado = @'
(function(cas,jb){function k(c){window.dispatchEvent(new KeyboardEvent('keydown',{code:c,bubbles:true}))}
var on=localStorage.getItem('gl_cas_off')!=='1';if(on!==cas)k('F10');
var L=[0,20,40,60],cur=+localStorage.getItem('gl_jb_nivel')||0,want=L.indexOf(jb);for(var i=0;i<(want-cur+4)%4;i++)k('F9');
return JSON.stringify({nitidez:localStorage.getItem('gl_cas_off')!=='1',video_suave_ms:L[+localStorage.getItem('gl_jb_nivel')||0]})})(CAS,JB)
'@
    $estado = $estado -replace "`r?`n", ' '
    $orig = Avaliar "JSON.stringify({off:localStorage.getItem('gl_cas_off'),jb:localStorage.getItem('gl_jb_nivel')})"
    Log "estado original da pessoa: $orig"
    $fases = @(@('true', 0), @('false', 0), @('false', 20), @('false', 40), @('true', 20))
    foreach ($f in $fases) {
        $r = Avaliar ($estado.Replace('CAS', $f[0]).Replace('JB', [string]$f[1]))
        Log "=== FASE nitidez=$($f[0]) video_suave=$($f[1]) ms -> $r"
        Start-Sleep 3; Avaliar "@$js|ler_zerar" | Out-Null
        $tf = Get-Date
        while (((Get-Date) - $tf).TotalSeconds -lt $FaseSeg) { Start-Sleep $IntervaloQualidade; Log ('qualidade: ' + (Avaliar "@$js|qualidade")) }
        Log ('FASE resultado: ' + (Avaliar "@$js|ler"))
    }
    # volta ao que a pessoa tinha (as escolhas de F9/F10 ficam salvas no app)
    $o = $orig | ConvertFrom-Json -ErrorAction SilentlyContinue; if ($o -is [string]) { $o = $o | ConvertFrom-Json -ErrorAction SilentlyContinue }
    if ($o) { $cas = if ($o.off -eq '1') { 'false' } else { 'true' }; $jb = @(0, 20, 40, 60)[[int]('0' + $o.jb)]; Log ('estado restaurado: ' + (Avaliar ($estado.Replace('CAS', $cas).Replace('JB', [string]$jb)))) }
    Log 'FIM OK'
    exit 0
}
$t0 = Get-Date; $ultJanela = Get-Date
while (((Get-Date) - $t0).TotalMinutes -lt $Minutos) {
    Start-Sleep $IntervaloQualidade
    Log ('qualidade: ' + (Avaliar "@$js|qualidade"))
    if (((Get-Date) - $ultJanela).TotalSeconds -ge $JanelaSuavidade) { Log ('janela suavidade/atraso: ' + (Avaliar "@$js|ler_zerar")); $ultJanela = Get-Date }
}
Log ('janela final: ' + (Avaliar "@$js|ler"))
Log 'FIM OK'
