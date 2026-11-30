# SO LEITURA. Acha duplicatas provaveis no D: a partir da lista do robocopy (nome + tamanho + data iguais),
# confirma por amostra de conteudo (64 KB do inicio, do meio e do fim) e resume por pasta.
# Uso: hd_duplicatas.ps1 -Lista <saida do robocopy /L /S /BYTES /FP /TS> [-MinMB 1] [-Saida <tsv>]
param([Parameter(Mandatory)][string]$Lista, [int]$MinMB = 1, [string]$Saida = '')
$ErrorActionPreference = 'Stop'
$rx = [regex]'^\s*(\d+)\s+(\d{4}/\d\d/\d\d \d\d:\d\d:\d\d)\s+(.+)$'
$grupos = New-Object 'System.Collections.Generic.Dictionary[string,System.Collections.Generic.List[string]]'
$tam = @{}
$min = [int64]$MinMB * 1MB
foreach ($l in [IO.File]::ReadLines($Lista)) {
    $m = $rx.Match($l); if (-not $m.Success) { continue }
    $b = [int64]$m.Groups[1].Value; if ($b -lt $min) { continue }
    $p = $m.Groups[3].Value.Trim()
    if ($p -match '^D:\\\$RECYCLE\.BIN\\') { continue }
    $k = [IO.Path]::GetFileName($p).ToLowerInvariant() + '|' + $b + '|' + $m.Groups[2].Value
    if (-not $grupos.ContainsKey($k)) { $grupos[$k] = New-Object 'System.Collections.Generic.List[string]'; $tam[$k] = $b }
    $grupos[$k].Add($p)
}
function Amostra([string]$p, [int64]$b) {
    $fs = [IO.File]::Open($p, 'Open', 'Read', 'ReadWrite')
    try {
        $sha = [Security.Cryptography.SHA256]::Create(); $buf = New-Object byte[] 65536
        foreach ($pos in @(0, [math]::Max(0, [int64]($b / 2)), [math]::Max(0, $b - 65536))) {
            [void]$fs.Seek($pos, 'Begin'); $n = $fs.Read($buf, 0, 65536); [void]$sha.TransformBlock($buf, 0, $n, $null, 0)
        }
        [void]$sha.TransformFinalBlock($buf, 0, 0); [BitConverter]::ToString($sha.Hash)
    } finally { $fs.Dispose() }
}
$dups = New-Object System.Collections.Generic.List[object]
$extra = [int64]0; $nGr = 0; $falhas = 0
foreach ($k in $grupos.Keys) {
    $lst = $grupos[$k]; if ($lst.Count -lt 2) { continue }
    $b = $tam[$k]
    $porHash = @{}
    foreach ($p in $lst) { try { $h = Amostra $p $b; if (-not $porHash[$h]) { $porHash[$h] = New-Object System.Collections.Generic.List[string] }; $porHash[$h].Add($p) } catch { $falhas++ } }
    foreach ($h in $porHash.Keys) {
        $c = $porHash[$h]; if ($c.Count -lt 2) { continue }
        $nGr++; $extra += $b * ($c.Count - 1)
        foreach ($p in $c) { $dups.Add([pscustomobject]@{ Grupo = $nGr; Bytes = $b; Caminho = $p }) }
    }
}
"Grupos de duplicatas confirmadas: {0:N0}   Espaco ocupado pelas copias extras: {1:N2} GB   (falhas de leitura: {2})" -f $nGr, ($extra / 1GB), $falhas
if ($Saida) { $dups | Export-Csv -Path $Saida -Delimiter "`t" -NoTypeInformation -Encoding UTF8; "Lista completa: $Saida" }
# Resumo: em cada grupo, quais pastas de 1o nivel tem as copias
$par = @{}
foreach ($g in ($dups | Group-Object Grupo)) {
    $tops = @($g.Group | ForEach-Object { ($_.Caminho -split '\\')[1] } | Sort-Object -Unique)
    $k = $tops -join '  +  '
    $par[$k] = [double]$par[$k] + $g.Group[0].Bytes * ($g.Count - 1)
}
"`nOnde estao as copias extras (pastas de 1o nivel envolvidas):"
$par.GetEnumerator() | Sort-Object Value -Descending | Select-Object -First 30 | ForEach-Object { "{0,8:N2} GB  {1}" -f ($_.Value / 1GB), $_.Key }
