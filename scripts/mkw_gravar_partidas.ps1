# Gravador das partidas de teste do MKW 0.1.19: a cada vez que o jogo abre e fecha, copia o logs\mkw.log para
# medicoes\mkw\P<numero>_<rotulo>.log (rotulo escrito pelo atalho de teste em medicoes\mkw\jogo_proximo.txt) e resume.
# Para sozinho depois de -Horas ou quando existir medicoes\mkw\PARAR.
param([double]$Horas = 3)
$ErrorActionPreference = 'Continue'
$GameLog = 'C:\Games\mkw-recomp-0.1.18\mkw-recomp\logs\mkw.log'; $OutDir = 'C:\OtimizacaoPC\medicoes\mkw'
$fim = (Get-Date).AddHours($Horas); $n = 0
while ((Get-Date) -lt $fim -and -not (Test-Path "$OutDir\PARAR")) {
    $game = Get-Process mkw -ErrorAction SilentlyContinue
    if (-not $game) { Start-Sleep 3; continue }
    $rotulo = (Get-Content "$OutDir\jogo_proximo.txt" -ErrorAction SilentlyContinue | Select-Object -First 1)
    $t0 = Get-Date
    while (Get-Process mkw -ErrorAction SilentlyContinue) { Start-Sleep 3 }
    Start-Sleep 3; $n++
    $nome = 'P{0}_{1}' -f $n, (($rotulo -split ' ')[0])
    Copy-Item $GameLog "$OutDir\$nome.log" -Force -ErrorAction SilentlyContinue
    $t = Get-Content "$OutDir\$nome.log" -ErrorAction SilentlyContinue
    $sp = @($t | Select-String 'game: speed ([\d.]+)x' | ForEach-Object { [double]$_.Matches[0].Groups[1].Value })
    $ex = (($t | Select-String 'frametime: exit' | Select-Object -Last 1).Line -replace '.*exit: ', '')
    '{0} | {1} | {2:N1} min | vel. media {3:N2}x (<0,95: {4}) | trocas {5} | {6}' -f $nome, $rotulo, ((Get-Date) - $t0).TotalMinutes, ($sp | Measure-Object -Average).Average, @($sp | Where-Object { $_ -lt 0.95 }).Count, ($t | Select-String 'interval \d -> \d').Count, $ex
}
'FIM OK'
