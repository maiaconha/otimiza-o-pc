# Limpeza do SSD, parte 3 (administrador, por causa de Program Files). Aprovado pela pessoa em 2026-11-13:
# "pode limpar os caches dos emuladores" e "pode apagar o adobe creative cloud tambem".
# - Caches de shader do eden e do lichii (recriados pelos emuladores) para a Lixeira.
# - Restos da Adobe (Photoshop ja desinstalado; Creative Cloud sem registro de desinstalacao) para a Lixeira.
# Confere as entradas $I. Lista do que saiu fica no log, para desfazer pela Lixeira.
param([switch]$DryRun)
$raiz = 'C:\OtimizacaoPC'
Start-Transcript -Path "$raiz\logs\limpeza_ssd_parte3_$(Get-Date -Format yyyyMMdd_HHmmss).log" -Force | Out-Null
$ok = $true
function Livre { [math]::Round((Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='C:'").FreeSpace / 1GB, 2) }
try {
    $ra = 'C:\Users\Admin\AppData\Roaming'; $la = 'C:\Users\Admin\AppData\Local'
    if (Get-Process | Where-Object { $_.Name -match '^(eden|lichii)' }) { throw 'eden ou lichii aberto. Feche e rode de novo.' }
    if (Get-Process | Where-Object { $_.Path -like '*\Adobe\*' }) { throw 'Processo da Adobe aberto. Nada foi movido.' }
    $alvos = @(
        "$ra\eden\cache\shader", "$ra\lichii\cache\shader",
        'C:\Program Files\Adobe', 'C:\Program Files (x86)\Adobe',
        'C:\Program Files\Common Files\Adobe', 'C:\Program Files (x86)\Common Files\Adobe',
        'C:\ProgramData\Adobe', "$la\Adobe", "$ra\Adobe"
    ) | Where-Object { Test-Path -LiteralPath $_ }
    # Atalhos de inicializacao da Adobe que ficariam quebrados
    foreach ($k in 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run', 'HKLM:\Software\Microsoft\Windows\CurrentVersion\Run', 'HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Run') {
        $p = Get-ItemProperty $k -ErrorAction SilentlyContinue
        if ($p) { $p.PSObject.Properties | Where-Object { $_.Value -is [string] -and $_.Value -match '\\Adobe\\' } | ForEach-Object { "AVISO: inicializacao aponta para Adobe: $k -> $($_.Name) = $($_.Value)" } }
    }
    Add-Type -AssemblyName Microsoft.VisualBasic
    $sid = ([Security.Principal.WindowsIdentity]::GetCurrent()).User.Value
    $bin = "C:\`$Recycle.Bin\$sid"
    $antesI = @(Get-ChildItem -LiteralPath $bin -Force -Filter '$I*' -ErrorAction SilentlyContinue).Count
    "C: livre antes: $(Livre) GB | usuario: $sid"
    foreach ($a in $alvos) {
        $gb = [math]::Round(((Get-ChildItem -LiteralPath $a -Recurse -File -Force -ErrorAction SilentlyContinue | Measure-Object Length -Sum).Sum) / 1GB, 2)
        $mc = (Get-ChildItem -LiteralPath $a -Recurse -Force -ErrorAction SilentlyContinue | ForEach-Object { $_.FullName.Length } | Measure-Object -Maximum).Maximum
        if ($mc -gt 250) { "PULADO (caminho de $mc caracteres, a Lixeira apagaria em definitivo): $a"; continue }
        if ($DryRun) { "[DryRun] Lixeira: $a ($gb GB)"; continue }
        try {
            [Microsoft.VisualBasic.FileIO.FileSystem]::DeleteDirectory($a, 'OnlyErrorDialogs', 'SendToRecycleBin')
        } catch { "AVISO: $a nao saiu inteiro ($($_.Exception.Message))" }
        if (Test-Path -LiteralPath $a) { "PARCIAL: sobrou algo em $a (arquivo em uso ou protegido)" } else { "Lixeira: $a ($gb GB)" }
    }
    if (-not $DryRun) { "Entradas `$I: $antesI -> $(@(Get-ChildItem -LiteralPath $bin -Force -Filter '$I*' -ErrorAction SilentlyContinue).Count)" }
    "C: livre depois: $(Livre) GB (libera de verdade ao esvaziar a Lixeira)"
} catch { $ok = $false; "ERRO: $($_.Exception.Message)" }
if ($ok) { "`nFIM OK" } else { "`nFIM ERRO" }
Stop-Transcript | Out-Null
