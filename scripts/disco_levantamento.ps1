# Levantamento SO LEITURA do que ocupa espaco no C:. Nao apaga nada.
$raiz = 'C:\OtimizacaoPC'
$ts = Get-Date -Format 'yyyyMMdd_HHmmss'
Start-Transcript -Path "$raiz\logs\disco_levantamento_$ts.log" -Force | Out-Null
$ok = $false
function Tam([string]$p) {
    if (-not (Test-Path -LiteralPath $p)) { return $null }
    $it = Get-Item -LiteralPath $p -Force -ErrorAction SilentlyContinue
    if ($it -and -not $it.PSIsContainer) { return [double]$it.Length }
    $s = 0.0
    try {
        $o = New-Object System.IO.EnumerationOptions
        $o.RecurseSubdirectories = $true; $o.IgnoreInaccessible = $true; $o.AttributesToSkip = [IO.FileAttributes]::ReparsePoint
        foreach ($f in [IO.Directory]::EnumerateFiles($p, '*', $o)) { try { $s += (New-Object IO.FileInfo $f).Length } catch {} }
    } catch {
        Get-ChildItem -LiteralPath $p -Recurse -Force -File -ErrorAction SilentlyContinue | ForEach-Object { $s += $_.Length }
    }
    return $s
}
try {
    $L = $env:LOCALAPPDATA; $R = $env:APPDATA; $U = $env:USERPROFILE
    $alvos = [ordered]@{
        'Lixeira (C:\$Recycle.Bin)'                      = 'C:\$Recycle.Bin'
        'Temp do usuario (%TEMP%)'                       = $env:TEMP
        'Temp do Windows (C:\Windows\Temp)'              = 'C:\Windows\Temp'
        'Windows Update - downloads'                     = 'C:\Windows\SoftwareDistribution\Download'
        'Otimizacao de Entrega (cache)'                  = 'C:\Windows\ServiceProfiles\NetworkService\AppData\Local\Microsoft\Windows\DeliveryOptimization\Cache'
        'Windows.old'                                    = 'C:\Windows.old'
        '$WINDOWS.~BT'                                   = 'C:\$WINDOWS.~BT'
        'Dumps de memoria (MEMORY.DMP)'                  = 'C:\Windows\MEMORY.DMP'
        'Minidumps'                                      = 'C:\Windows\Minidump'
        'LiveKernelReports'                              = 'C:\Windows\LiveKernelReports'
        'Relatorios de erro (WER, ProgramData)'          = 'C:\ProgramData\Microsoft\Windows\WER'
        'Relatorios de erro (WER, usuario)'              = "$L\Microsoft\Windows\WER"
        'CrashDumps de apps'                             = "$L\CrashDumps"
        'Cache de shaders DirectX (D3DSCache)'           = "$L\D3DSCache"
        'Cache de shaders AMD (DxCache)'                 = "$L\AMD\DxCache"
        'Cache de shaders AMD (DxcCache)'                = "$L\AMD\DxcCache"
        'Cache de shaders AMD (VkCache)'                 = "$L\AMD\VkCache"
        'Edge - cache'                                   = "$L\Microsoft\Edge\User Data\Default\Cache"
        'Edge - Code Cache'                              = "$L\Microsoft\Edge\User Data\Default\Code Cache"
        'Edge Beta - cache'                              = "$L\Microsoft\Edge Beta\User Data\Default\Cache"
        'Opera GX - cache'                               = "$L\Opera Software\Opera GX Stable\Cache"
        'Opera - cache'                                  = "$L\Opera Software\Opera Stable\Cache"
        'Chrome - cache'                                 = "$L\Google\Chrome\User Data\Default\Cache"
        'Discord - cache'                                = "$R\discord\Cache"
        'Discord - Code Cache'                           = "$R\discord\Code Cache"
        'Epic Launcher - webcache'                       = "$L\EpicGamesLauncher\Saved\webcache_4430"
        'Epic Launcher - logs'                           = "$L\EpicGamesLauncher\Saved\Logs"
        'Fortnite - logs'                                = "$L\FortniteGame\Saved\Logs"
        'Fortnite - crashes'                             = "$L\FortniteGame\Saved\Crashes"
        'Fortnite - demos/replays'                       = "$L\FortniteGame\Saved\Demos"
        'Steam - htmlcache'                              = "$L\Steam\htmlcache"
        'Spotify - cache'                                = "$L\Spotify\Data"
        'Downloads'                                      = "$U\Downloads"
        'Projeto - logs'                                 = "$raiz\logs"
        'Projeto - medicoes'                             = "$raiz\medicoes"
        'Projeto - backups'                              = "$raiz\backups"
        'Projeto - ferramentas'                          = "$raiz\ferramentas"
        'hiberfil.sys (hibernacao)'                      = 'C:\hiberfil.sys'
        'pagefile.sys (paginacao - NAO mexer)'           = 'C:\pagefile.sys'
        'swapfile.sys'                                   = 'C:\swapfile.sys'
    }
    $res = foreach ($k in $alvos.Keys) {
        $t = Tam $alvos[$k]
        if ($t -ne $null) { [pscustomobject]@{ Item = $k; GB = [math]::Round($t / 1GB, 2); Caminho = $alvos[$k] } }
    }
    "=== Itens conhecidos (GB) ==="
    $res | Sort-Object GB -Descending | Format-Table -AutoSize | Out-String -Width 220

    "=== Maiores arquivos do projeto (>100 MB) ==="
    Get-ChildItem $raiz -Recurse -File -Force -ErrorAction SilentlyContinue | Where-Object Length -gt 100MB | Sort-Object Length -Descending | ForEach-Object { "{0,8:N2} GB  {1}" -f ($_.Length/1GB), $_.FullName }

    "`n=== Pastas de primeiro nivel em C:\ (GB) ==="
    Get-ChildItem 'C:\' -Directory -Force -ErrorAction SilentlyContinue | Where-Object { -not ($_.Attributes -band [IO.FileAttributes]::ReparsePoint) } | ForEach-Object { [pscustomobject]@{ GB = [math]::Round((Tam $_.FullName)/1GB,2); Pasta = $_.FullName } } | Sort-Object GB -Descending | Select-Object -First 15 | Format-Table -AutoSize | Out-String -Width 200

    "=== Pastas de primeiro nivel em AppData\Local (GB, top 15) ==="
    Get-ChildItem $L -Directory -Force -ErrorAction SilentlyContinue | Where-Object { -not ($_.Attributes -band [IO.FileAttributes]::ReparsePoint) } | ForEach-Object { [pscustomobject]@{ GB = [math]::Round((Tam $_.FullName)/1GB,2); Pasta = $_.Name } } | Sort-Object GB -Descending | Select-Object -First 15 | Format-Table -AutoSize | Out-String -Width 200

    "=== Pastas de primeiro nivel em AppData\Roaming (GB, top 10) ==="
    Get-ChildItem $R -Directory -Force -ErrorAction SilentlyContinue | Where-Object { -not ($_.Attributes -band [IO.FileAttributes]::ReparsePoint) } | ForEach-Object { [pscustomobject]@{ GB = [math]::Round((Tam $_.FullName)/1GB,2); Pasta = $_.Name } } | Sort-Object GB -Descending | Select-Object -First 10 | Format-Table -AutoSize | Out-String -Width 200

    "=== Downloads: maiores arquivos (top 20) ==="
    Get-ChildItem "$U\Downloads" -File -Force -ErrorAction SilentlyContinue | Sort-Object Length -Descending | Select-Object -First 20 | ForEach-Object { "{0,8:N2} GB  {1:yyyy-MM-dd}  {2}" -f ($_.Length/1GB), $_.LastWriteTime, $_.Name }

    "`n=== Hibernacao ==="
    try { $h = Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Power' -ErrorAction Stop; "HibernateEnabled = $($h.HibernateEnabled) | HiberFileType = $($h.HiberFileType)" } catch { "nao lido" }
    $ok = $true
} catch { "ERRO: $($_.Exception.Message)" }
if ($ok) { "`nFIM OK" } else { "`nFIM ERRO" }
Stop-Transcript | Out-Null
