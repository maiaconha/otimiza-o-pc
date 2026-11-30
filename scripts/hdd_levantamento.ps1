# hdd_levantamento.ps1 - SO LEITURA. Soma tamanho/quantidade de arquivos de cada pasta de uma unidade
# usando apenas metadados (nomes, tamanhos, datas, atributos). Nao abre nenhum arquivo.
# Separa o que esta gravado no disco do que e "somente on-line" (placeholder do Dropbox/OneDrive).
# Nao entra em junctions/links simbolicos. Um fluxo so, sem paralelismo.
param(
    [string]$Raiz = 'D:\',
    [string]$Saida = 'C:\OtimizacaoPC\medicoes\hdd',
    [int]$Nivel2MinGB = 1
)
$ErrorActionPreference = 'Continue'
$ts = Get-Date -Format 'yyyyMMdd_HHmmss'
New-Item -ItemType Directory -Force $Saida | Out-Null
Start-Transcript -Path "C:\OtimizacaoPC\logs\hdd_levantamento_$ts.log" | Out-Null
try {
    $RECALL = 0x400000 -bor 0x40000 -bor 0x1000   # RECALL_ON_DATA_ACCESS, RECALL_ON_OPEN, OFFLINE
    $cronometro = [Diagnostics.Stopwatch]::StartNew()

    function Medir-Pasta([string]$caminho) {
        $r = [ordered]@{ Arquivos = 0; BytesLocal = [double]0; BytesNuvem = [double]0; ArqNuvem = 0
                         Pastas = 0; Erros = 0; LinksPulados = 0; MaisNovo = [datetime]::MinValue; MaiorArq = [double]0 }
        $pilha = New-Object System.Collections.Generic.Stack[string]
        $pilha.Push($caminho)
        while ($pilha.Count -gt 0) {
            $d = $pilha.Pop()
            try { $itens = @(([System.IO.DirectoryInfo]$d).EnumerateFileSystemInfos('*')) }
            catch { $r.Erros++; continue }
            foreach ($i in $itens) {
                $a = [int]$i.Attributes
                if ($a -band 0x10) {
                    $r.Pastas++
                    if (($a -band 0x400) -and -not ($i.FullName -like '*Dropbox*')) { $r.LinksPulados++; continue }
                    $pilha.Push($i.FullName)
                } else {
                    $r.Arquivos++
                    $t = [double]$i.Length
                    if ($a -band $RECALL) { $r.BytesNuvem += $t; $r.ArqNuvem++ } else { $r.BytesLocal += $t }
                    if ($t -gt $r.MaiorArq) { $r.MaiorArq = $t }
                    if ($i.LastWriteTime -gt $r.MaisNovo) { $r.MaisNovo = $i.LastWriteTime }
                }
            }
        }
        return $r
    }

    $linhas = New-Object System.Collections.Generic.List[object]
    $topo = @(Get-ChildItem -LiteralPath $Raiz -Force -ErrorAction SilentlyContinue)
    foreach ($t in $topo) {
        if (-not $t.PSIsContainer) {
            $linhas.Add([pscustomobject]@{ Nivel=1; Pasta=$t.FullName; GB_local=[math]::Round($t.Length/1GB,3); GB_nuvem=0; Arquivos=1; ArqNuvem=0; Erros=0; Links=0; MaisNovo=$t.LastWriteTime; MaiorArqGB=[math]::Round($t.Length/1GB,3) })
            continue
        }
        if ($t.Name -in 'System Volume Information','$RECYCLE.BIN') {
            $linhas.Add([pscustomobject]@{ Nivel=1; Pasta=$t.FullName; GB_local=$null; GB_nuvem=$null; Arquivos=$null; ArqNuvem=$null; Erros='sem acesso (sistema)'; Links=0; MaisNovo=$null; MaiorArqGB=$null }); continue }
        Write-Host ("[{0:N0}s] {1}" -f $cronometro.Elapsed.TotalSeconds, $t.FullName)
        $r = Medir-Pasta $t.FullName
        $linhas.Add([pscustomobject]@{ Nivel=1; Pasta=$t.FullName; GB_local=[math]::Round($r.BytesLocal/1GB,3); GB_nuvem=[math]::Round($r.BytesNuvem/1GB,3); Arquivos=$r.Arquivos; ArqNuvem=$r.ArqNuvem; Erros=$r.Erros; Links=$r.LinksPulados; MaisNovo=$r.MaisNovo; MaiorArqGB=[math]::Round($r.MaiorArq/1GB,3) })
        if (($r.BytesLocal + $r.BytesNuvem) -ge $Nivel2MinGB*1GB) {
            foreach ($s in @(Get-ChildItem -LiteralPath $t.FullName -Force -Directory -ErrorAction SilentlyContinue)) {
                if (([int]$s.Attributes -band 0x400) -and -not ($s.FullName -like '*Dropbox*')) { continue }
                $q = Medir-Pasta $s.FullName
                if (($q.BytesLocal + $q.BytesNuvem) -lt 0.2GB) { continue }
                $linhas.Add([pscustomobject]@{ Nivel=2; Pasta=$s.FullName; GB_local=[math]::Round($q.BytesLocal/1GB,3); GB_nuvem=[math]::Round($q.BytesNuvem/1GB,3); Arquivos=$q.Arquivos; ArqNuvem=$q.ArqNuvem; Erros=$q.Erros; Links=$q.LinksPulados; MaisNovo=$q.MaisNovo; MaiorArqGB=[math]::Round($q.MaiorArq/1GB,3) })
            }
        }
    }
    $csv = Join-Path $Saida "pastas_D_$ts.csv"
    $linhas | Export-Csv $csv -NoTypeInformation -Encoding UTF8
    $tot = ($linhas | Where-Object Nivel -eq 1 | Measure-Object GB_local -Sum).Sum
    Write-Host ("Total local (nivel 1): {0:N1} GB. Tempo: {1:N0} s. CSV: {2}" -f $tot, $cronometro.Elapsed.TotalSeconds, $csv)
    Write-Host 'FIM OK'
} catch {
    Write-Host "Erro: $($_.Exception.Message)"
    Write-Host 'FIM ERRO'
} finally { Stop-Transcript | Out-Null }
