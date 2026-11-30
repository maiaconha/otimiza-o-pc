# Confere um .zip do backup contra a origem e grava os arquivos que faltaram num zip complementar (System.IO.Compression).
# Arquivos travados/sem permissao sao pulados e listados. So le a origem; so cria o zip novo.
# Uso: backup_zip_faltantes.ps1 -Zip <zip existente ou ''> -Saida <zip novo> -Grupos 'base|item1,item2;base2|item3' -Excluir 'a,b,c' [-SoMedir]
param([string]$Zip = '', [Parameter(Mandatory)][string]$Saida, [Parameter(Mandatory)][string]$Grupos, [string]$Excluir = '', [string]$ExcluirExt = '', [switch]$SoMedir)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression, System.IO.Compression.FileSystem
$exc = @('Cache', 'Code Cache', 'GPUCache', 'GrShaderCache', 'DawnCache', 'DawnWebGPUCache', 'DawnGraphiteCache', 'ShaderCache', 'Crashpad', 'blob_storage', 'Service Worker') + @($Excluir -split ',' | Where-Object { $_ })
$ja = New-Object 'System.Collections.Generic.HashSet[string]' ([StringComparer]::OrdinalIgnoreCase)
if ($Zip -and (Test-Path -LiteralPath $Zip)) { $za = [IO.Compression.ZipFile]::OpenRead($Zip); foreach ($e in $za.Entries) { [void]$ja.Add($e.FullName.Replace('\', '/')) }; $za.Dispose() }
$faltam = New-Object System.Collections.Generic.List[object]
foreach ($g in ($Grupos -split ';')) {
    $base, $itens = $g -split '\|'; $base = $base.TrimEnd('\')
    foreach ($i in ($itens -split ',')) {
        $p = Join-Path $base $i; if (-not (Test-Path -LiteralPath $p)) { continue }
        $it = Get-Item -LiteralPath $p -Force
        $fs = if ($it.PSIsContainer) { Get-ChildItem -LiteralPath $p -Recurse -Force -File -ErrorAction SilentlyContinue } else { @($it) }
        foreach ($f in $fs) {
            $rel = $f.FullName.Substring($base.Length + 1)
            if (@($rel -split '\\' | Where-Object { $exc -contains $_ }).Count) { continue }
            if ($ExcluirExt -and (@($ExcluirExt -split ',') -contains $f.Extension.ToLower())) { continue }
            $nome = $rel.Replace('\', '/')
            if (-not $ja.Contains($nome)) { $faltam.Add([pscustomobject]@{ Caminho = $f.FullName; Nome = $nome; Bytes = $f.Length }) }
        }
    }
}
"Ja no zip: {0} | Faltando: {1} arquivos, {2:N2} GB" -f $ja.Count, $faltam.Count, ((($faltam | Measure-Object Bytes -Sum).Sum) / 1GB)
$faltam | Group-Object { ($_.Nome -split '/')[0..[math]::Min(2, ($_.Nome -split '/').Count - 2)] -join '/' } | ForEach-Object { [pscustomobject]@{ GB = (($_.Group | Measure-Object Bytes -Sum).Sum / 1GB); N = $_.Count; P = $_.Name } } | Sort-Object GB -Descending | Select-Object -First 12 | ForEach-Object { "  {0,6:N2} GB {1,6} arq  {2}" -f $_.GB, $_.N, $_.P }
if ($SoMedir -or $faltam.Count -eq 0) { return }
$fsOut = [IO.File]::Open($Saida, 'Create', 'ReadWrite', 'None')
$zo = New-Object IO.Compression.ZipArchive($fsOut, [IO.Compression.ZipArchiveMode]::Create)
$okN = 0; $okB = 0L; $puladas = New-Object System.Collections.Generic.List[string]
foreach ($x in $faltam) {
    try {
        $src = [IO.File]::Open($x.Caminho, 'Open', 'Read', 'ReadWrite, Delete')
        try {
            $e = $zo.CreateEntry($x.Nome, [IO.Compression.CompressionLevel]::Optimal)
            $lw = (Get-Item -LiteralPath $x.Caminho -Force).LastWriteTime; if ($lw.Year -lt 1981 -or $lw.Year -gt 2106) { $lw = Get-Date }; try { $e.LastWriteTime = $lw } catch { }
            $dst = $e.Open(); try { $src.CopyTo($dst) } finally { $dst.Dispose() }
            $okN++; $okB += $x.Bytes
        } finally { $src.Dispose() }
    } catch { $puladas.Add("$($x.Caminho) :: $($_.Exception.Message)") }
}
$zo.Dispose(); $fsOut.Dispose()
"Gravado {0}: {1} de {2} arquivos ({3:N2} GB originais), zip {4:N2} GB" -f (Split-Path $Saida -Leaf), $okN, $faltam.Count, ($okB / 1GB), ((Get-Item -LiteralPath $Saida).Length / 1GB)
if ($puladas.Count) { "Pulados (em uso/sem permissao): $($puladas.Count)"; $puladas | Select-Object -First 15 | ForEach-Object { "  $_" } }
$chk = [IO.Compression.ZipFile]::OpenRead($Saida); "Conferido: o zip novo abre e tem $($chk.Entries.Count) entradas"; $chk.Dispose()
