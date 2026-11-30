# SO LEITURA. A partir do TSV do hd_duplicatas.ps1, escolhe em cada grupo UMA copia para manter e lista as outras para a Lixeira.
# Regras:
#  - So sai copia que esteja em pasta de download (rank 1) ou de backup/bagunca (rank 2). Copias em qualquer outra pasta
#    (Roms, Emuladores, SteamLibrary, Musicas HDD, Imagens, projetos...) nunca saem (rank 0).
#  - Mantem a copia de menor rank; empate: caminho mais curto, depois ordem alfabetica.
#  - Grupo em que nao sobraria nenhuma copia: ignorado. Arquivo que nao existe mais: ignorado.
#  - Para no limite -MaxGB (para caber na Lixeira), comecando pelos maiores.
param([Parameter(Mandatory)][string]$Tsv, [Parameter(Mandatory)][string]$Saida, [double]$MaxGB = 30, [string]$Relatorio = '')
$ErrorActionPreference = 'Stop'
$rank1 = 'downloads 2025', 'downloads 2026', 'Downloads', 'download', 'Torrents', 'Soulseek Downloads'
$rank2 = 'backup', 'backup 2025', 'backup 2026', 'backup de novo puta merda', 'backup dnv', 'backup fim de ano', 'backup pc 2.0',
         'backup pc 3.0', 'backup pc dnv pqp', 'backup pc setembro', 'bagunça', 'bagunçadesktop', 'formatei o PC', 'desktop etc',
         'tralha desktop', 'arrumar dps', 'good shit', 'Nova pasta', 'Nova pasta (2)', 'Nova pasta (3)', 'Nova pasta (4)',
         'Nova pasta (5)', 'Nova pasta (6)', 'pen drive backup'
function Rank($p) { $r = ($p -split '\\')[1]; if ($rank2 -contains $r) { 2 } elseif ($rank1 -contains $r) { 1 } else { 0 } }
$linhas = Import-Csv -Path $Tsv -Delimiter "`t" -Encoding UTF8
$sair = New-Object System.Collections.Generic.List[object]
$rel = New-Object System.Collections.Generic.List[string]
foreach ($g in ($linhas | Group-Object Grupo)) {
    $c = @($g.Group | Where-Object { Test-Path -LiteralPath $_.Caminho } | ForEach-Object { [pscustomobject]@{ P = $_.Caminho; B = [int64]$_.Bytes; R = (Rank $_.Caminho) } })
    if ($c.Count -lt 2) { continue }
    # Fica: menor rank; empate: pasta mais organizada (caminho mais fundo), depois alfabetica.
    $manter = $c | Sort-Object R, @{ e = { ($_.P -split '\\').Count }; Descending = $true }, P | Select-Object -First 1
    $raizManter = ($manter.P -split '\\')[1]
    # Sai so: copia em backup (rank 2) ou download (rank 1, e so se a que fica estiver numa pasta organizada, rank 0),
    # e NUNCA dentro da mesma pasta raiz da que fica (evita quebrar projetos e colecoes organizadas).
    $fora = @($c | Where-Object { $_.P -ne $manter.P -and (($_.P -split '\\')[1] -ne $raizManter) -and ($_.R -eq 2 -or ($_.R -eq 1 -and $manter.R -eq 0)) })
    if (-not $fora) { continue }
    foreach ($f in $fora) { $sair.Add([pscustomobject]@{ P = $f.P; B = $f.B; Mantem = $manter.P }) }
}
$total = [int64]0; $lista = New-Object System.Collections.Generic.List[string]
foreach ($x in ($sair | Sort-Object B -Descending)) {
    if (($total + $x.B) / 1GB -gt $MaxGB) { continue }
    $total += $x.B; $lista.Add($x.P); $rel.Add(("{0:N3} GB`tSAI: {1}`tFICA: {2}" -f ($x.B / 1GB), $x.P, $x.Mantem))
}
$lista | Set-Content -Path $Saida -Encoding UTF8
if ($Relatorio) { $rel | Set-Content -Path $Relatorio -Encoding UTF8 }
"Copias extras elegiveis: {0:N0} arquivos, {1:N2} GB" -f $sair.Count, ((($sair | Measure-Object B -Sum).Sum) / 1GB)
"Selecionadas neste lote (limite {0} GB): {1:N0} arquivos, {2:N2} GB -> {3}" -f $MaxGB, $lista.Count, ($total / 1GB), $Saida
"`nPor pasta de origem (o que sai):"
$sair | Where-Object { $lista.Contains($_.P) } | Group-Object { ($_.P -split '\\')[1] } | ForEach-Object { [pscustomobject]@{ GB = (($_.Group | Measure-Object B -Sum).Sum / 1GB); N = $_.Count; Pasta = $_.Name } } | Sort-Object GB -Descending | ForEach-Object { "{0,8:N2} GB {1,6} arq  {2}" -f $_.GB, $_.N, $_.Pasta }
