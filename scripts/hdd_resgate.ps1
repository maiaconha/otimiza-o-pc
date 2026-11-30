# hdd_resgate.ps1 - Copia pastas do HD D: (falhando) para outro disco, com baixo estresse.
# - robocopy, UM fluxo so (sem /MT), uma pasta por vez, retomavel (rodar de novo pula o que ja foi copiado).
# - Nao altera nada no D: (so le). Pula junctions (/XJ) e arquivos "somente on-line" do Dropbox (/XA:O).
# - Vigia o D:: se por 3 min seguidos a leitura ficar < 5 MB/s E o tempo por leitura > 100 ms, para tudo e avisa.
# - Nao deixa o destino descer de -MinLivreGB livres.
# - No fim confere quantidade e tamanho (origem x destino) e o SHA-256 de uma amostra.
# Desfazer: mandar a pasta de destino para a Lixeira (nada no D: e mudado).
param(
    [string[]]$Origens = @('D:\VampireSurvivorsModding','D:\Restaurar','D:\Dropbox\chatgpt backup','D:\Spotify iPhone backup'),
    [string]$Destino = 'C:\ResgateHD',
    [double]$MinLivreGB = 20,
    [int]$AmostraHash = 12,
    [switch]$DryRun
)
$ErrorActionPreference = 'Continue'
$ts = Get-Date -Format 'yyyyMMdd_HHmmss'
$logDir = 'C:\OtimizacaoPC\logs'
Start-Transcript -Path "$logDir\hdd_resgate_$ts.log" | Out-Null
$rcLog = "$logDir\hdd_resgate_robocopy_$ts.log"
$RECALL = 0x400000 -bor 0x40000 -bor 0x1000
$falhou = $false

function Medir([string]$p) {
    $n = 0; $b = [double]0; $nuvem = 0
    $pilha = New-Object System.Collections.Generic.Stack[string]; $pilha.Push($p)
    while ($pilha.Count) {
        $d = $pilha.Pop()
        try { $it = @(([IO.DirectoryInfo]$d).EnumerateFileSystemInfos('*')) } catch { continue }
        foreach ($i in $it) {
            $a = [int]$i.Attributes
            if ($a -band 0x10) { if (-not ($a -band 0x400) -or $i.FullName -like '*\Dropbox\*') { $pilha.Push($i.FullName) }; continue }
            if ($a -band $RECALL) { $nuvem++; continue }
            $n++; $b += $i.Length
        }
    }
    return @{ N = $n; B = $b; Nuvem = $nuvem }
}

try {
    $livre = (Get-PSDrive C).Free / 1GB
    Write-Host ("C: livre agora: {0:N2} GB (minimo {1} GB)" -f $livre, $MinLivreGB)
    $plano = foreach ($o in $Origens) {
        if (-not (Test-Path -LiteralPath $o)) { Write-Host "NAO EXISTE: $o"; $falhou = $true; continue }
        $m = Medir $o
        [pscustomobject]@{ Origem = $o; Dest = (Join-Path $Destino (Split-Path $o -Leaf)); Arquivos = $m.N; GB = [math]::Round($m.B/1GB,3); SoNuvem = $m.Nuvem }
    }
    $plano | Format-Table -AutoSize | Out-String -Width 200 | Write-Host
    $total = ($plano | Measure-Object GB -Sum).Sum
    Write-Host ("Total a copiar: {0:N2} GB. C: ficaria com ~{1:N2} GB livres." -f $total, ($livre - $total))
    if ($DryRun) {
        Write-Host 'DryRun: nada copiado.'
        if (($livre - $total) -lt $MinLivreGB) { Write-Host 'AVISO: nao cabe tudo acima do minimo; as ultimas pastas seriam puladas.' }
        Write-Host 'FIM OK'; return
    }
    New-Item -ItemType Directory -Force $Destino | Out-Null

    foreach ($p in $plano) {
        $livre = (Get-PSDrive C).Free / 1GB
        if (($livre - $p.GB) -lt $MinLivreGB) { Write-Host ("PULADA (espaco): {0} precisa {1} GB, C: tem {2:N2}" -f $p.Origem, $p.GB, $livre); $falhou = $true; continue }
        Write-Host ""; Write-Host ("=== {0:HH:mm:ss} Copiando {1} -> {2} ({3} GB)" -f (Get-Date), $p.Origem, $p.Dest, $p.GB)
        $argsRc = @("`"$($p.Origem)`"", "`"$($p.Dest)`"", '/E', '/R:1', '/W:1', '/XJ', '/XA:O', '/COPY:DAT', '/DCOPY:T', '/NP', '/NDL', '/FP', '/BYTES', "/LOG+:`"$rcLog`"", '/TEE')
        $proc = Start-Process robocopy.exe -ArgumentList $argsRc -NoNewWindow -PassThru -RedirectStandardOutput "$env:TEMP\hdd_rc_$ts.out"
        $null = $proc.Handle   # sem isto o PowerShell 5.1 perde o ExitCode
        $lentos = 0; $inicio = Get-Date
        while (-not $proc.HasExited) {
            Start-Sleep -Seconds 10
            if ($proc.HasExited) { break }
            try {
                $c = (Get-Counter '\PhysicalDisk(1 D:)\Disk Read Bytes/sec','\PhysicalDisk(1 D:)\Avg. Disk sec/Read' -SampleInterval 2 -MaxSamples 1 -ErrorAction Stop).CounterSamples
                $mbs = $c[0].CookedValue / 1MB; $lat = $c[1].CookedValue
                if ($mbs -lt 5 -and $lat -gt 0.1) { $lentos++ } else { $lentos = 0 }
                if ((((Get-Date) - $inicio).TotalSeconds % 60) -lt 12) { Write-Host ("  {0:HH:mm:ss} D: {1:N1} MB/s, {2:N0} ms por leitura" -f (Get-Date), $mbs, ($lat*1000)) }
                if ($lentos -ge 15) {   # ~3 min (15 x ~12 s)
                    Write-Host 'PARADO: o D: ficou 3 min lendo < 5 MB/s com > 100 ms por leitura. Pode ser hora de parar de usar o disco.'
                    Stop-Process -Id $proc.Id -Force; $falhou = $true; throw 'HD lento demais'
                }
            } catch { if ($_.Exception.Message -eq 'HD lento demais') { throw } }
        }
        $proc.WaitForExit()
        $rc = $proc.ExitCode
        $dur = ((Get-Date) - $inicio).TotalSeconds
        Write-Host ("robocopy saiu com {0} em {1:N0} s (~{2:N1} MB/s). 0-7 = ok; 8+ = algum arquivo falhou." -f $rc, $dur, ($p.GB*1024/[math]::Max($dur,1)))
        if ($rc -ge 8) { $falhou = $true; Write-Host 'Arquivos com erro (do log do robocopy):'; Select-String -Path $rcLog -Pattern 'ERROR \d+' | Select-Object -Last 30 | ForEach-Object { '  ' + $_.Line } }

        # Conferencia
        $mo = Medir $p.Origem; $md = Medir $p.Dest
        $okCont = ($mo.N -eq $md.N) -and ([math]::Abs($mo.B - $md.B) -lt 1)
        Write-Host ("Conferencia: origem {0} arquivos / {1:N0} bytes; destino {2} / {3:N0} -> {4}" -f $mo.N, $mo.B, $md.N, $md.B, $(if($okCont){'IGUAL'}else{'DIFERENTE'}))
        if (-not $okCont) { $falhou = $true }
        $arqs = @(Get-ChildItem -LiteralPath $p.Dest -Recurse -File -Force -ErrorAction SilentlyContinue | Where-Object { $_.Length -lt 200MB })
        $amostra = @($arqs | Get-Random -Count ([math]::Min($AmostraHash, $arqs.Count)))
        $iguais = 0
        foreach ($a in $amostra) {
            $rel = $a.FullName.Substring($p.Dest.Length)
            $h1 = (Get-FileHash -LiteralPath ($p.Origem + $rel) -Algorithm SHA256 -ErrorAction SilentlyContinue).Hash
            $h2 = (Get-FileHash -LiteralPath $a.FullName -Algorithm SHA256).Hash
            if ($h1 -and $h1 -eq $h2) { $iguais++ } else { Write-Host "  HASH DIFERENTE ou ilegivel: $rel"; $falhou = $true }
        }
        Write-Host ("SHA-256 da amostra: {0}/{1} iguais" -f $iguais, $amostra.Count)
    }
    Write-Host ("C: livre no fim: {0:N2} GB" -f ((Get-PSDrive C).Free/1GB))
    if ($falhou) { Write-Host 'FIM ERRO' } else { Write-Host 'FIM OK' }
} catch {
    Write-Host "Erro: $($_.Exception.Message)"; Write-Host 'FIM ERRO'
} finally { Stop-Transcript | Out-Null }
