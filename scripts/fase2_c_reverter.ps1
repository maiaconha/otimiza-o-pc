# FASE 2 (c) Disco - REVERTER: restaura da Lixeira os itens enviados por fase2_c_aplicar.ps1.
# Le a lista em C:\OtimizacaoPC\backups\c\lixeira_*.csv (a mais recente, ou a indicada em -Lista).
# Usa o comando "Restaurar" da propria Lixeira do Windows (Shell). Nao apaga nada.
# Uso (sem administrador):
#   powershell -NoProfile -ExecutionPolicy Bypass -File C:\OtimizacaoPC\scripts\fase2_c_reverter.ps1 -DryRun
#   powershell -NoProfile -ExecutionPolicy Bypass -File C:\OtimizacaoPC\scripts\fase2_c_reverter.ps1
#   ... -Lista C:\OtimizacaoPC\backups\c\lixeira_20261110_120000.csv
# Observacao: item que a pessoa ja esvaziou da Lixeira nao tem mais volta; o script avisa.
param(
    [string]$Lista = '',
    [switch]$DryRun
)

$ErrorActionPreference = 'Stop'
$ts = Get-Date -Format 'yyyyMMdd_HHmmss'
$logDir = 'C:\OtimizacaoPC\logs'
if (-not (Test-Path $logDir)) { New-Item -ItemType Directory -Path $logDir | Out-Null }
$modo = if ($DryRun) { 'DRYRUN' } else { 'REAL' }
Start-Transcript -Path (Join-Path $logDir "fase2_c_reverter_${modo}_$ts.log") | Out-Null
$ok = $true
$falhas = 0

try {
    if (-not $Lista) {
        $ult = Get-ChildItem 'C:\OtimizacaoPC\backups\c' -Filter 'lixeira_*.csv' -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending | Select-Object -First 1
        if (-not $ult) { throw 'Nenhuma lista lixeira_*.csv em C:\OtimizacaoPC\backups\c. Nada para reverter.' }
        $Lista = $ult.FullName
    }
    if (-not (Test-Path -LiteralPath $Lista)) { throw "Lista nao encontrada: $Lista" }
    "Modo: $modo | Lista: $Lista"
    $linhas = @(Import-Csv -LiteralPath $Lista)
    "Itens na lista: $($linhas.Count)"

    # Mapa dos itens da Lixeira pelo caminho fisico ($R...) usando o Shell do Windows.
    $shell = New-Object -ComObject Shell.Application
    $lixeira = $shell.Namespace(10)
    if (-not $lixeira) { throw 'Nao consegui abrir a Lixeira pelo Shell.' }
    $mapa = @{}
    foreach ($it in @($lixeira.Items())) { $mapa[[string]$it.Path] = $it }
    "Itens visiveis na Lixeira: $($mapa.Count)"

    foreach ($l in $linhas) {
        $orig = $l.Original
        $fisico = Join-Path $l.PastaLixeira $l.ArquivoR
        if (Test-Path -LiteralPath $orig) { "JA EXISTE no lugar original (nao sobrescrevo): $orig"; continue }
        $item = $null
        if ($mapa.ContainsKey($fisico)) { $item = $mapa[$fisico] }
        else {
            # Plano B: procura pelo par pasta de origem + nome
            $pai = Split-Path $orig -Parent; $nome = Split-Path $orig -Leaf
            foreach ($k in $mapa.Keys) {
                $c = $mapa[$k]
                $de = [string]$c.ExtendedProperty('System.Recycle.DeletedFrom')
                if ($de -ieq $pai -and ([string]$c.Name -ieq $nome -or [IO.Path]::GetFileNameWithoutExtension([string]$c.Name) -ieq [IO.Path]::GetFileNameWithoutExtension($nome))) { $item = $c; break }
            }
        }
        if (-not $item) {
            $falhas++
            "NAO ESTA MAIS NA LIXEIRA (ja esvaziado?): $orig  [$($l.ArquivoR)]"
            continue
        }
        if ($DryRun) { "[DRYRUN] restauraria: $orig  ($([math]::Round([double]$l.Bytes/1GB,2)) GB)"; continue }

        $feito = $false
        try { $item.InvokeVerb('undelete'); $feito = $true } catch { }
        if (-not $feito) {
            foreach ($v in @($item.Verbs())) { if (($v.Name -replace '&', '') -match '^(Restaurar|Restore)$') { $v.DoIt(); $feito = $true; break } }
        }
        if (-not $feito) { $falhas++; "Nao achei o comando Restaurar para: $orig"; continue }
        $limite = (Get-Date).AddSeconds(120)
        while (-not (Test-Path -LiteralPath $orig) -and (Get-Date) -lt $limite) { Start-Sleep -Milliseconds 500 }
        if (Test-Path -LiteralPath $orig) {
            $iRestante = Test-Path -LiteralPath (Join-Path $l.PastaLixeira $l.ArquivoI)
            "RESTAURADO: $orig" + $(if ($iRestante) { ' (aviso: a entrada $I ainda aparece; confira a Lixeira)' } else { ' (entrada $I removida pela Lixeira: conferido)' })
        } else { $falhas++; "Restauracao nao confirmada em 120 s: $orig" }
    }
    if ($falhas -gt 0) { throw "$falhas item(ns) nao restaurado(s). Veja as linhas acima." }
} catch {
    $ok = $false
    "ERRO: $($_.Exception.Message)"
}
if ($ok) { 'FIM OK' } else { 'FIM ERRO' }
Stop-Transcript | Out-Null
