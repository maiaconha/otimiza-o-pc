# Libera espaco no SSD (C:) mandando para a LIXEIRA itens aprovados pela pessoa em 26/11/2026. Nada e apagado de vez.
# Lote 1: sobras de teste do Longshot, instaladores/zips ja usados, copias repetidas, TEMP com mais de 1 dia.
# Lote 2: HookshotBuilder, Documents\Codex_backup, Documents\Untitled (sessao do Pro Tools). Rodar so depois de esvaziar a Lixeira.
# Antes de cada item confere se cabe na Lixeira do C: (cheia, o Windows apagaria de vez); depois confere a entrada $I.
# Uso: powershell -NoProfile -ExecutionPolicy Bypass -File ssd_lixeira.ps1 -Lote 1 [-DryRun]
param([Parameter(Mandatory = $true)][ValidateSet(1, 2, 3, 4, 5, 6, 7, 8, 9)][int]$Lote, [switch]$DryRun)
$ErrorActionPreference = 'Stop'
$raiz = 'C:\OtimizacaoPC'
$stamp = Get-Date -Format 'yyyyMMdd_HHmmss'
Start-Transcript -Path "$raiz\logs\ssd_lixeira_lote${Lote}_$stamp.log" | Out-Null
try {
    Add-Type -AssemblyName Microsoft.VisualBasic
    $U = $env:USERPROFILE; $D = "$U\Downloads"; $R = 'C:\Recomps'
    $itens = switch ($Lote) {
        1 {
            @("$raiz\backups\longshot_cache_E6_20261125_004217",
              "$raiz\backups\longshot_vkpipelines_INCHADO_20261125_214428",
              "$raiz\backups\longshot_cache_ANTES",
              "$D\Metal_Developer_Tools6.2Windows.exe", "$D\iMazing3forWindows.exe", "$D\iTunes64Setup.exe", "$D\iCloudSetup.exe",
              "$D\SideloadlySetup64.exe", "$D\SideloadlySetup64 (1).exe", "$D\tor-browser-windows-x86_64-portable-16.0.1.exe",
              "$D\XJAUS-1.2.2-win-x64-setup.exe", "$D\LongshotLauncher-v1.0.0-windows-x64-setup.exe", "$D\mkw-recomp-0.1.18-windows-x64.zip",
              "$R\LongshotLauncher-v1.0.0-windows-x64-setup.exe", "$R\LongshotLauncher-v1.2.0-windows-x64-setup.exe",
              "$R\LongshotBuilder-v3.2.0-windows-x64.zip", "$R\NX2Apple-windows-x64.zip", "$R\NX2Apple-windows-x64 (1).zip",
              "$R\NX2Apple-windows-x64", "$R\LongshotBuilder-v3.0.0-rc.5-windows-x64") +
            @(Get-ChildItem $env:TEMP -Force -ErrorAction SilentlyContinue |
                Where-Object { $_.Name -ne 'claude' -and $_.LastWriteTime -lt (Get-Date).AddDays(-1) } | ForEach-Object FullName)
        }
        2 {
            # (+ o que nao coube no lote 1: a Lixeira ja tinha 1,7 GB de antes)
            @("$env:LOCALAPPDATA\HookshotBuilder", "$R\HookshotBuilder.exe", "$R\HookshotBuilder.exe.lnk",
              "$U\Documents\Codex_backup", "$U\Documents\Untitled", "$R\LongshotBuilder-v3.0.0-rc.5-windows-x64") +
            @(Get-ChildItem $env:TEMP -Force -ErrorAction SilentlyContinue |
                Where-Object { $_.Name -ne 'claude' -and $_.LastWriteTime -lt (Get-Date).AddDays(-1) } | ForEach-Object FullName)
        }
        3 {
            # 26/11 (2a rodada): runtimes do Codex repetidos e versoes antigas dos emuladores sem saves dentro.
            # Fica: eglantine-windows-x86_64-pgo (1) (tem nand com saves do sistema, keys e configs por jogo).
            $E = 'C:\Emuladores'
            @("$U\Documents\.cache", "$E\eglantine built 181126", "$E\eglantine-windows-x86_64-pgo (2)", "$E\eglantine-windows-x86_64-pgo (3)",
              "$E\Fritchii-v6.1", "$E\Fritchii-v6.2", "$E\lichii-windows-x86_64-pgo (2")
        }
        4 {
            # 26/11 (2a varredura): instalador do Avid esquecido no TEMP, backup de ACL do Dropbox do Windows antigo,
            # instaladores extraidos da AMD (ja instalados), zip e .pdb do Dozer, .ipa do TIDAL.
            $Dz = 'C:\Emuladores\Dozer-0.2.0-windows-x86_64'
            @("$env:TEMP\{9A87564B-00C5-40F6-A40E-A61DB3C2AA21}", "$raiz\backups\dropbox_permissoes_20261113_164800.acl",
              'C:\AMD\Chipset_Software', 'C:\AMD\RyzenMasterExtraction',
              "$Dz.zip", "$Dz\Dozer-0.2.0-windows-x86_64\dozer.pdb", "$Dz\Dozer-0.2.0-windows-x86_64\dozer-cli.pdb",
              "$D\com.aspiro.TIDAL_2.176.1.ipa")
        }
        5 {
            # 28/11: Lichii Polaris. Instaladores ja instalados (fica o json-v3.12.0.tar.gz da build) e o cache
            # do ThinLTO (regeneravel; a proxima build linka mais devagar). Aprovado pela pessoa.
            $LP = 'C:\Dev\Lichii-Polaris'
            @("$LP\downloads\LLVM-22.1.8-win64.exe", "$LP\downloads\python-3.13.9-amd64.exe",
              "$LP\downloads\glslang-16.6.0.zip", "$LP\downloads\vs_BuildTools.exe", "$LP\lto-cache")
        }
        6 {
            # 28/11 (noite), aprovado pela pessoa: Codex antigo, meus backups velhos, instaladores ja usados, emuladores repetidos
            # (sem dados: fica eglantine (1), que tem user\nand e keys), sobras de build do Zelda (LongshotLauncher\work).
            $E = 'C:\Emuladores'
            @("$U\Documents\.codex\sessions", "$U\.cache\codex-runtimes",
              "$raiz\backups\longshot_cache_ANTES", "$raiz\backups\greenlight",
              "$D\vlc-3.0.24-win64.exe", "$D\qbittorrent_5.3.0_x64_setup.exe", "$D\fdm_x64_setup.exe", "$D\Free Download Manager Installer.exe",
              "$D\ChatGPT Installer.exe", "$D\Claude Setup.exe", "$D\iloader-windows-x64.msi", "$D\iloader-windows-x64.exe",
              "$D\XFly-Setup-0.1.5.exe", "$D\SoulseekQt-2026-4-30-64bit.exe", "$D\FFmpeg_v2.2.2_for_Audacity_on_Windows_64bit.exe",
              "$D\MPC-Audio-Decoder_Setup.exe", "$D\iPAGet_1.0.0_windows-x64.msi", "$D\LastFM_Scrobbler_3.1.29.msi", "$D\kart-recomp-0.2.1-windows.zip",
              "$E\eglantine-windows-x86_64-pgo", "$E\guarana",
              "$env:LOCALAPPDATA\LongshotLauncher\work")
        }
        7 {
            # 28/11 (noite), aprovado: Lichii-Polaris. Feito: scripts, downloads, evidence, packages, source, build-official.
            # tools\VS2022 (Visual Studio Build Tools) e tools\LLVM estao registrados como programas: saem pelo desinstalador.
            $T = 'C:\Dev\Lichii-Polaris\tools'
            @("$T\Python", "$T\Qt", "$T\glslang")
        }
        8 {
            # 29/11, aprovado ('pode limpar esse codexandroid'): partes rebaixaveis do kit Android do Codex. FICAM: device\ (o .wvd
            # gerado), logs\, scripts .ps1/.py e textos. Lote 9 (sdk, downloads) so depois de esvaziar a Lixeira.
            $W = "$env:LOCALAPPDATA\Temp\CodexAndroidWV"
            @("$W\avd", "$W\.uv-cache", "$W\.venv", "$W\java", "$W\frida-server-17.1.3-x86_64", "$W\frida-server-x86_64")
        }
        9 {
            $W = "$env:LOCALAPPDATA\Temp\CodexAndroidWV"
            @("$W\sdk", "$W\downloads")
        }
    }
    # Nada roda compilando (TEMP de build em uso quebra compilacoes) nem o Longshot aberto
    $ocupado = Get-Process cl, clang, 'clang++', ld, lld, ninja, msbuild, longshot -ErrorAction SilentlyContinue
    if ($ocupado) { throw "Processos em uso: $(($ocupado.Name | Sort-Object -Unique) -join ', '). Rode de novo depois." }

    $sid = [Security.Principal.WindowsIdentity]::GetCurrent().User.Value
    $bin = "C:\`$Recycle.Bin\$sid"
    $volGuid = ((Get-CimInstance Win32_Volume -Filter "DriveLetter='C:'").DeviceID -replace '^\\\\\?\\Volume', '' -replace '\\$', '')
    $maxMB = (Get-ItemProperty "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\BitBucket\Volume\$volGuid" -ErrorAction SilentlyContinue).MaxCapacity
    if (-not $maxMB) { throw 'Nao achei a capacidade da Lixeira do C:.' }
    function BinBytes { $s = 0; Get-ChildItem $bin -Force -Recurse -File -ErrorAction SilentlyContinue | ForEach-Object { $s += $_.Length }; $s }
    function SizeOf($p) { $i = Get-Item -LiteralPath $p -Force; if ($i.PSIsContainer) { $s = 0; Get-ChildItem -LiteralPath $p -Force -Recurse -File -ErrorAction SilentlyContinue | ForEach-Object { $s += $_.Length }; $s } else { $i.Length } }
    function TemI($orig, $desde) {
        foreach ($f in Get-ChildItem $bin -Force -Filter '$I*' -ErrorAction SilentlyContinue | Where-Object { $_.LastWriteTime -ge $desde }) {
            $b = [IO.File]::ReadAllBytes($f.FullName)
            if ($b.Length -gt 28) { $p = [Text.Encoding]::Unicode.GetString($b, 28, $b.Length - 28).TrimEnd([char]0); if ($p -ieq $orig) { return $true } }
        }
        return $false
    }
    $limite = [int64]$maxMB * 1MB * 0.97
    $usado = BinBytes
    Write-Output ("Lixeira do C: {0:N2} GB usados de {1:N2} GB" -f ($usado / 1GB), ($maxMB / 1024))
    $total = 0; $feitos = 0; $pulados = @()
    foreach ($p in $itens) {
        if (-not (Test-Path -LiteralPath $p)) { Write-Output "  (nao existe) $p"; continue }
        $sz = SizeOf $p
        if ($usado + $sz -gt $limite) { $pulados += $p; Write-Output ("  NAO CABE NA LIXEIRA ({0:N2} GB): {1}" -f ($sz / 1GB), $p); continue }
        # 26/11: Documents\Codex_backup (5,34 GB) foi APAGADO DE VEZ: quando o Windows nao consegue reciclar (caminhos longos),
        # DeleteDirectory(..., SendToRecycleBin) apaga em silencio. Pasta com caminho >= 240 caracteres nao e tocada.
        if ((Get-Item -LiteralPath $p -Force).PSIsContainer) {
            $longo = Get-ChildItem -LiteralPath $p -Force -Recurse -ErrorAction SilentlyContinue | Where-Object { $_.FullName.Length -ge 240 } | Select-Object -First 1
            if ($longo) { $pulados += $p; Write-Output "  PULADO (caminho longo, o Windows apagaria de vez em vez de reciclar): $p"; continue }
        }
        Write-Output ("  {0,8:N2} GB  {1}" -f ($sz / 1GB), $p)
        if ($DryRun) { $usado += $sz; $total += $sz; continue }
        $antes = (Get-Date).AddSeconds(-2)
        try {
            if ((Get-Item -LiteralPath $p -Force).PSIsContainer) {
                [Microsoft.VisualBasic.FileIO.FileSystem]::DeleteDirectory($p, 'OnlyErrorDialogs', 'SendToRecycleBin')
            } else {
                [Microsoft.VisualBasic.FileIO.FileSystem]::DeleteFile($p, 'OnlyErrorDialogs', 'SendToRecycleBin')
            }
        } catch { Write-Output "      erro ao mover (em uso?): $($_.Exception.Message)"; continue }
        if (Test-Path -LiteralPath $p) { Write-Output '      continua no lugar (parte em uso?)'; continue }
        if (TemI $p $antes) { Write-Output '      na Lixeira ($I conferido)' } else { Write-Output '      ATENCAO: sumiu mas nao achei o $I; lote interrompido'; break }
        $usado += $sz; $total += $sz; $feitos++
    }
    Write-Output ("Total {0}: {1:N2} GB em {2} itens{3}" -f $(if ($DryRun) { 'previsto' } else { 'movido' }), ($total / 1GB), $(if ($DryRun) { '(simulacao)' } else { $feitos }), $(if ($pulados) { "; $($pulados.Count) nao couberam" } else { '' }))
    Write-Output ("Livre no C: agora {0:N1} GB (o espaco volta ao esvaziar a Lixeira)" -f ((New-Object IO.DriveInfo 'C').AvailableFreeSpace / 1GB))
    if ($DryRun) { Write-Output 'DryRun: nada foi movido.' }
    Write-Output 'FIM OK'
} catch {
    Write-Output "FIM ERRO: $($_.Exception.Message)"
} finally {
    Stop-Transcript | Out-Null
}
