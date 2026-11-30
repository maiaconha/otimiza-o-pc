# Move itens para a Lixeira (nunca apaga de vez) e confere a entrada $I de cada um. Sem administrador.
# Uso: lixeira_mover.ps1 -Itens 'C:\a','D:\b' [-DryRun]
#      lixeira_mover.ps1 -ListaArquivo lista.txt [-DryRun]    (um caminho por linha, UTF-8)
# Protecoes:
#  - pula caminhos com mais de 250 caracteres (a Lixeira apagaria de vez) e qualquer coisa dentro do OneDrive;
#  - antes de mover, confere por unidade se o total + o que ja esta na Lixeira cabe no limite dela (MaxCapacity);
#    se nao couber, ABORTA sem mover nada (a Lixeira cheia apagaria itens antigos de vez);
#  - depois de mover, confere em lote que cada item tem uma entrada $I nova com o caminho original.
# ATENCAO (medido neste PC): o cleanmgr esvazia a Lixeira; nao rodar cleanmgr com itens que ainda importam nela.
param([string[]]$Itens = @(), [string]$ListaArquivo = '', [switch]$DryRun)
$raiz = 'C:\OtimizacaoPC'
$ts = Get-Date -Format 'yyyyMMdd_HHmmss'
Start-Transcript -Path "$raiz\logs\lixeira_mover_$ts.log" -Force | Out-Null
$ok = $true
try {
    Add-Type -AssemblyName Microsoft.VisualBasic
    $sid = ([Security.Principal.WindowsIdentity]::GetCurrent()).User.Value
    if ($ListaArquivo) { $Itens = @($Itens) + @(Get-Content -LiteralPath $ListaArquivo -Encoding UTF8 | Where-Object { $_.Trim() } | ForEach-Object { $_.Trim() }) }
    $Itens = @($Itens | Select-Object -Unique)
    "Modo: " + $(if ($DryRun) { 'SIMULACAO (nada sera movido)' } else { 'MOVER PARA A LIXEIRA' }) + "   Itens: $($Itens.Count)"

    function LerI($f) { try { $b = [IO.File]::ReadAllBytes($f); if ($b[0] -eq 2) { [Text.Encoding]::Unicode.GetString($b, 28, $b.Length - 28).TrimEnd([char]0) } else { [Text.Encoding]::Unicode.GetString($b, 24, 520).TrimEnd([char]0) } } catch { '' } }
    function Lixeira($l) { "${l}:\`$Recycle.Bin\$sid" }
    $guid = @{}; $cur = $null
    foreach ($x in (& mountvol.exe 2>$null)) { if ($x -match '\\\\\?\\Volume(\{[0-9a-f-]+\})\\') { $cur = $Matches[1] } elseif ($cur -and $x.Trim() -match '^([A-Z]):\\$') { $guid[$Matches[1]] = $cur; $cur = $null } }
    function CapacidadeBytes($l) {
        $g = $guid[$l]; if (-not $g) { return $null }
        $v = (Get-ItemProperty "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\BitBucket\Volume\$g" -ErrorAction SilentlyContinue)
        if ($v.NukeOnDelete -eq 1) { return -1 }
        if ($v.MaxCapacity) { [int64]$v.MaxCapacity * 1MB } else { $null }
    }
    $oneDrive = @($env:OneDrive, $env:OneDriveConsumer, $env:OneDriveCommercial) | Where-Object { $_ }

    # 1) Medir
    $plano = New-Object System.Collections.Generic.List[object]
    foreach ($p in $Itens) {
        if (-not (Test-Path -LiteralPath $p)) { "PULADO (nao existe): $p"; continue }
        if ($oneDrive | Where-Object { $p -like "$_\*" -or $p -eq $_ }) { "PULADO (dentro do OneDrive): $p"; continue }
        $it = Get-Item -LiteralPath $p -Force
        if ($it.PSIsContainer) {
            $fs = @(Get-ChildItem -LiteralPath $p -Recurse -Force -ErrorAction SilentlyContinue)
            $tam = ($fs | Where-Object { -not $_.PSIsContainer } | Measure-Object Length -Sum).Sum
            $longo = $fs | Where-Object { $_.FullName.Length -gt 250 } | Select-Object -First 1
        } else { $tam = $it.Length; $longo = $null }
        if ($longo -or $p.Length -gt 250) { "PULADO (caminho longo, a Lixeira apagaria de vez): $p"; continue }
        $plano.Add([pscustomobject]@{ Caminho = $p; Pasta = $it.PSIsContainer; Bytes = [int64]$tam; Unidade = $p.Substring(0, 1).ToUpper() })
    }

    # 2) Conferir se cabe na Lixeira de cada unidade
    foreach ($g in ($plano | Group-Object Unidade)) {
        $l = $g.Name; $cap = CapacidadeBytes $l
        $soma = ($g.Group | Measure-Object Bytes -Sum).Sum
        $jaNa = (Get-ChildItem (Lixeira $l) -Force -Recurse -File -ErrorAction SilentlyContinue | Measure-Object Length -Sum).Sum
        $maior = ($g.Group | Measure-Object Bytes -Maximum).Maximum
        "Unidade ${l}: {0} itens, {1:N2} GB a mover; Lixeira ja tem {2:N2} GB; limite {3}" -f $g.Count, ($soma / 1GB), ($jaNa / 1GB), $(if ($cap -eq -1) { 'NukeOnDelete (apaga direto!)' } elseif ($cap) { '{0:N2} GB' -f ($cap / 1GB) } else { 'desconhecido' })
        if ($cap -eq -1 -or -not $cap) { throw "Lixeira de ${l}: sem limite conhecido ou configurada para apagar direto; abortado sem mover nada." }
        if (($soma + $jaNa) -gt ($cap * 0.95)) { throw ("Nao cabe na Lixeira de ${l}: {0:N2} GB + {1:N2} GB > 95% de {2:N2} GB. Divida em lotes menores ou esvazie a Lixeira antes. Nada foi movido." -f ($soma / 1GB), ($jaNa / 1GB), ($cap / 1GB)) }
        if ($maior -gt $cap) { throw "Item maior que a Lixeira de ${l}; nada foi movido." }
    }
    "Total a mover: {0:N2} GB em {1} itens" -f ((($plano | Measure-Object Bytes -Sum).Sum) / 1GB), $plano.Count
    if ($DryRun) { $plano | Sort-Object Bytes -Descending | ForEach-Object { "SIMULACAO {0,8:N3} GB  {1}" -f ($_.Bytes / 1GB), $_.Caminho } }
    else {
        $livreAntes = @{}; foreach ($l in ($plano.Unidade | Select-Object -Unique)) { $livreAntes[$l] = (New-Object IO.DriveInfo $l).AvailableFreeSpace }
        $inicio = (Get-Date).AddSeconds(-5)
        # 3) Mover
        $falhou = @{}
        foreach ($x in $plano) {
            try {
                if ($x.Pasta) { [Microsoft.VisualBasic.FileIO.FileSystem]::DeleteDirectory($x.Caminho, 'OnlyErrorDialogs', 'SendToRecycleBin') }
                else { [Microsoft.VisualBasic.FileIO.FileSystem]::DeleteFile($x.Caminho, 'OnlyErrorDialogs', 'SendToRecycleBin') }
            } catch { "ERRO ao mover: $($x.Caminho) :: $($_.Exception.Message)"; $falhou[$x.Caminho] = 1; $ok = $false }
        }
        # 4) Conferir em lote
        $naLixeira = New-Object 'System.Collections.Generic.HashSet[string]' ([StringComparer]::OrdinalIgnoreCase)
        foreach ($l in ($plano.Unidade | Select-Object -Unique)) {
            Get-ChildItem (Lixeira $l) -Force -Filter '$I*' -ErrorAction SilentlyContinue | Where-Object { $_.LastWriteTime -ge $inicio -or $_.CreationTime -ge $inicio } | ForEach-Object { [void]$naLixeira.Add((LerI $_.FullName)) }
        }
        $nOk = 0; $bOk = [int64]0
        foreach ($x in $plano) {
            if ($falhou[$x.Caminho]) { continue }
            if ($naLixeira.Contains($x.Caminho)) { $nOk++; $bOk += $x.Bytes }
            elseif (Test-Path -LiteralPath $x.Caminho) { "ATENCAO: ainda existe (em uso?): $($x.Caminho)"; $ok = $false }
            else { "ERRO: sumiu sem entrada `$I na Lixeira: $($x.Caminho)"; $ok = $false }
        }
        "`nNa Lixeira com `$I conferido: {0} de {1} itens, {2:N2} GB" -f $nOk, $plano.Count, ($bOk / 1GB)
        foreach ($l in $livreAntes.Keys) { "${l}: livre {0:N2} GB -> {1:N2} GB (o espaco so volta quando a Lixeira for esvaziada)" -f ($livreAntes[$l] / 1GB), ((New-Object IO.DriveInfo $l).AvailableFreeSpace / 1GB) }
    }
} catch { "ERRO: $($_.Exception.Message)"; $ok = $false }
if ($ok) { "`nFIM OK" } else { "`nFIM ERRO" }
Stop-Transcript | Out-Null
