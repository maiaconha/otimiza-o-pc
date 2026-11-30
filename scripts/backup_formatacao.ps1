# Backup antes de formatar: Claude, Codex e itens importantes -> HD (D:). So copia (nada e apagado).
# Arquivos de texto (sessoes) vao em .zip; midia e saves copiados direto com robocopy.
# Fica de fora: caches, binarios que se baixam de novo, e arquivos de login (.credentials.json, auth.json).
param([string]$Destino = 'D:\BACKUP antes de formatar 2026-11-12', [switch]$Continuar)
$raiz = 'C:\OtimizacaoPC'
$ts = Get-Date -Format 'yyyyMMdd_HHmmss'
Start-Transcript -Path "$raiz\logs\backup_formatacao_$ts.log" -Force | Out-Null
$ok = $true
$U = 'C:\Users\Admin'
$tar = "$env:SystemRoot\System32\tar.exe"
function LivreD { [math]::Round((New-Object IO.DriveInfo 'D').AvailableFreeSpace / 1GB, 2) }
function Checa { if ((LivreD) -lt 0.6) { throw "D: com menos de 0,6 GB livre; parei para nao lotar o HD" } }
$excCache = @('Cache', 'Code Cache', 'GPUCache', 'GrShaderCache', 'DawnCache', 'DawnWebGPUCache', 'DawnGraphiteCache', 'ShaderCache', 'Crashpad', 'blob_storage', 'Service Worker')
function Zip($nome, [string[]]$extraExclude, [object[]]$grupos) {
    Checa
    $zip = Join-Path $Destino $nome
    $a = @('-a', '-c', '-f', $zip)
    foreach ($e in ($excCache + $extraExclude)) { $a += "--exclude=$e" }
    foreach ($g in $grupos) { $base = $g[0]; $itens = @($g[1] | Where-Object { Test-Path -LiteralPath (Join-Path $base $_) }); if ($itens) { $a += '-C'; $a += $base; $a += $itens } }
    $t0 = Get-Date
    $ErrorActionPreference = 'Continue'
    $saida = & $tar @a 2>&1 | ForEach-Object { "$_" }
    $cod = $LASTEXITCODE
    $ErrorActionPreference = 'Stop'
    $erros = @($saida | Where-Object { $_ -match '(?i)error|cannot|can.t|denied|failed' })
    if (-not (Test-Path -LiteralPath $zip)) { "${nome}: ZIP NAO CRIADO (codigo tar $cod)"; $saida | Select-Object -First 10 | ForEach-Object { "   $_" }; $script:ok = $false; return }
    "{0}: {1:N2} GB em {2:N0} s, codigo tar {3}, {4} avisos" -f $nome, ((Get-Item $zip).Length / 1GB), ((Get-Date) - $t0).TotalSeconds, $cod, $erros.Count
    $erros | Select-Object -First 15 | ForEach-Object { "   $_" }
    $n = (& $tar -tf $zip 2>$null | Measure-Object).Count
    "   conferido: o zip lista $n entradas"
    if ($n -lt 1) { $script:ok = $false }
}
function Copia($origem, $destRel, [string[]]$xd = @(), [string[]]$xf = @()) {
    if (-not (Test-Path -LiteralPath $origem)) { "PULADO (nao existe): $origem"; return }
    Checa
    $d = Join-Path $Destino $destRel
    $a = @($origem, $d, '/E', '/XJ', '/COPY:DAT', '/DCOPY:T', '/R:1', '/W:1', '/NP', '/NFL', '/NDL', '/NJH')
    if ($xd) { $a += '/XD'; $a += $xd }
    if ($xf) { $a += '/XF'; $a += $xf }
    $o = & robocopy.exe @a 2>$null
    $cod = $LASTEXITCODE
    $res = ($o | Where-Object { $_ -match '^\s*(Arquivos|Files|Bytes)\s*:' }) -join ' / '
    "{0} -> {1}: codigo {2} {3}" -f $origem, $destRel, $cod, ($res -replace '\s+', ' ')
    if ($cod -ge 8) { $script:ok = $false }
}
try {
    New-Item -ItemType Directory -Force $Destino, "$Destino\Importantes", "$Destino\Listas" | Out-Null
    "Destino: $Destino   D: livre $(LivreD) GB"

    if (-not $Continuar) {
    "`n=== 1) Claude ==="
    Zip 'Claude.zip' @('.credentials.json', 'claude-code', 'eglantine-tester', 'Spotify', 'Python', 'shell-snapshots') @(
        @($U, @('.claude', '.claude.json', '.claude.json.backup', 'claude-prompts')),
        @("$U\AppData\Local", @('Claude-Data', 'Claude', 'Claude-3p')),
        @("$U\AppData\Roaming", @('Claude')),
        @("$U\AppData\Local\Packages", @('Claude_pzs8sxrjxfjjc')))

    "`n=== 2) Codex ==="
    Zip 'Codex.zip' @('auth.json', '.sandbox-bin', '.sandbox', '.tmp', 'plugins', 'cache', 'pip', 'rustdesk', 'RustDesk', 'runtimes', 'bin') @(
        @($U, @('.codex')),
        @("$U\Documents", @('Codex')),
        @("$U\AppData\Local\Packages", @('OpenAI.Codex_2p2nqsd0c76g0')))

    "`n=== 3) Importantes ==="
    $I = 'Importantes'
    Copia "$U\Desktop" "$I\Area de Trabalho" @("$U\Desktop\NX2Apple") @('CreamInstaller*.exe', '*.lnk')
    Copia "$U\Downloads" "$I\Downloads"
    Copia "$U\Pictures" "$I\Imagens"
    Copia "$U\Videos" "$I\Videos"
    Copia "$U\Music" "$I\Musicas"
    } else { $I = 'Importantes'; "Continuando a partir do projeto Vampire Survivors" }
    Zip "$I\VampireSurvivorsModding (sem Tooling).zip" @('Tooling', 'bin', 'obj') (,@("$U\Documents", @('VampireSurvivorsModding')))
    Copia "$U\Documents\Curriculos (copia do HD)" "$I\Curriculos"
    Copia "$U\AppData\LocalLow" "$I\Saves de jogos\AppData-LocalLow" @('Unity', 'Microsoft', 'Temp') @()
    Copia "$U\AppData\Roaming\StardewValley" "$I\Saves de jogos\StardewValley"
    Copia "$U\AppData\Roaming\eden" "$I\Emuladores\eden (sem cache)" @("$U\AppData\Roaming\eden\cache", "$U\AppData\Roaming\eden\log")
    Copia "$U\AppData\Roaming\Azahar" "$I\Emuladores\Azahar (sem load e cache)" @("$U\AppData\Roaming\Azahar\load", "$U\AppData\Roaming\Azahar\cache", "$U\AppData\Roaming\Azahar\log", "$U\AppData\Roaming\Azahar\shaders")
    Copia "$U\AppData\Roaming\osu" "$I\Jogos\osu (dados)"
    Copia "$U\AppData\Roaming\Playnite" "$I\Apps\Playnite (biblioteca)"
    Copia "$U\AppData\Roaming\spicetify" "$I\Apps\spicetify"
    Copia "$U\AppData\Roaming\Image-Line" "$I\Apps\FL Studio (config)"
    Copia 'C:\Program Files (x86)\Steam\userdata' "$I\Steam userdata"
    Copia "$U\AppData\Local\FortniteGame\Saved\Config" "$I\Fortnite config"
    Copia 'C:\OtimizacaoPC' "$I\OtimizacaoPC (projeto)" @('C:\OtimizacaoPC\ferramentas') @('*.pml')
    Copia "$U\.ssh" "$I\Apps\.ssh"
    foreach ($f in "$U\.gitconfig", "$U\AppData\Roaming\Opera Software\Opera GX Stable\Default\Bookmarks", "$U\AppData\Local\Microsoft\Edge\User Data\Default\Bookmarks") {
        if (Test-Path -LiteralPath $f) { $n = (Split-Path (Split-Path (Split-Path $f)) -Leaf) -replace '[^\w ]', ''; $d = "$Destino\$I\Apps\Favoritos e config"; New-Item -ItemType Directory -Force $d | Out-Null; Copy-Item -LiteralPath $f -Destination "$d\$n - $(Split-Path $f -Leaf)" -Force; "copiado: $f" }
    }

    "`n=== 4) Listas para reinstalar ==="
    $L = "$Destino\Listas"
    $keys = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*', 'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*', 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*'
    Get-ItemProperty $keys -ErrorAction SilentlyContinue | Where-Object { $_.DisplayName -and -not $_.SystemComponent } | Sort-Object DisplayName -Unique | Select-Object DisplayName, DisplayVersion, Publisher, InstallLocation | Export-Csv "$L\programas_instalados.csv" -NoTypeInformation -Encoding UTF8
    "programas_instalados.csv: $((Import-Csv "$L\programas_instalados.csv").Count) programas"
    $ErrorActionPreference = 'Continue'
    & winget export -o "$L\winget_export.json" --accept-source-agreements --include-versions 2>$null | Out-Null
    "winget_export.json: " + (Test-Path "$L\winget_export.json")
    & pnputil.exe /enum-drivers 2>$null | Out-File "$L\drivers_terceiros.txt" -Encoding UTF8
    "drivers_terceiros.txt: ok"
    $ErrorActionPreference = 'Stop'
    $(foreach ($lib in 'C:\Program Files (x86)\Steam\steamapps', 'C:\SteamLibrary\steamapps', 'D:\SteamLibrary\steamapps') { Get-ChildItem $lib -Filter 'appmanifest_*.acf' -ErrorAction SilentlyContinue | ForEach-Object { "{0}`t{1}" -f $lib, [regex]::Match((Get-Content $_.FullName -Raw), '"name"\s+"([^"]+)"').Groups[1].Value } }) | Set-Content "$L\jogos_steam.txt" -Encoding UTF8
    "jogos_steam.txt: ok"
    Get-ChildItem 'C:\Games', 'D:\Games', 'D:\emuladores sw2', 'D:\Emuladores' -Directory -ErrorAction SilentlyContinue | ForEach-Object FullName | Set-Content "$L\pastas_de_jogos_e_emuladores.txt" -Encoding UTF8

    "`nTamanho total do backup: {0:N2} GB   D: livre agora: {1} GB" -f ((Get-ChildItem $Destino -Recurse -Force -File | Measure-Object Length -Sum).Sum / 1GB), (LivreD)
} catch { "ERRO: $($_.Exception.Message)"; $ok = $false }
if ($ok) { "`nFIM OK" } else { "`nFIM ERRO" }
Stop-Transcript | Out-Null
