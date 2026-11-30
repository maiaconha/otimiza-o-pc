# Limpeza do SSD, parte 1 (sem administrador). Aprovado pela pessoa em 2026-11-13:
# - backup de saves (Fear & Hunger, Minecraft Bedrock) antes das desinstalacoes;
# - runtime ANTIGO do Codex apagado em definitivo (caminho longo demais para a Lixeira; autorizado: "o antigo pode apagar");
# - Xcode_27.3_beta.xip e replays do Fortnite para a Lixeira, conferindo as entradas $I.
param([switch]$DryRun)
$raiz = 'C:\OtimizacaoPC'
$ts = Get-Date -Format 'yyyyMMdd_HHmmss'
Start-Transcript -Path "$raiz\logs\limpeza_ssd_parte1_$ts.log" -Force | Out-Null
$ok = $true
function Livre { [math]::Round((Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='C:'").FreeSpace / 1GB, 2) }
try {
    $u = $env:USERPROFILE; $la = $env:LOCALAPPDATA; $ra = $env:APPDATA
    "C: livre antes: $(Livre) GB"

    # 1. Backups de saves
    $bk = "$raiz\backups\saves_$ts"
    $saves = @{ 'FearAndHunger_www_save' = 'C:\SteamLibrary\steamapps\common\Fear & Hunger\www\save'; 'MinecraftBedrock' = "$ra\Minecraft Bedrock" }
    foreach ($k in $saves.Keys) {
        $o = $saves[$k]
        if (-not (Test-Path -LiteralPath $o)) { "Sem pasta: $o"; continue }
        if ($DryRun) { "[DryRun] copiaria $o -> $bk\$k"; continue }
        New-Item -ItemType Directory -Force "$bk\$k" | Out-Null
        Get-ChildItem -LiteralPath $o -Force | Copy-Item -Destination "$bk\$k" -Recurse -Force
        $nO = (Get-ChildItem -LiteralPath $o -Recurse -File -Force).Count; $nB = (Get-ChildItem -LiteralPath "$bk\$k" -Recurse -File -Force).Count
        if ($nO -ne $nB) { throw "Backup incompleto de $o ($nB de $nO arquivos)." }
        "Backup ok: $k ($nB arquivos) em $bk\$k"
    }

    # 2. Runtime antigo do Codex: apagamento definitivo autorizado
    $velho = Get-ChildItem "$u\.cache\codex-runtimes" -Directory -Filter 'codex-primary-runtime.previous-a8883028*' -ErrorAction SilentlyContinue
    foreach ($v in $velho) {
        $gb = [math]::Round(((Get-ChildItem -LiteralPath $v.FullName -Recurse -File -Force -ErrorAction SilentlyContinue | Measure-Object Length -Sum).Sum) / 1GB, 2)
        if ($DryRun) { "[DryRun] apagaria em definitivo: $($v.FullName) ($gb GB)"; continue }
        & cmd.exe /c rd /s /q "\\?\$($v.FullName)"
        if (Test-Path -LiteralPath $v.FullName) { throw "Nao consegui apagar $($v.FullName)" }
        "Apagado em definitivo (autorizado): $($v.FullName) ($gb GB)"
    }

    # 3. Para a Lixeira, conferindo as entradas $I
    Add-Type -AssemblyName Microsoft.VisualBasic
    $sid = ([Security.Principal.WindowsIdentity]::GetCurrent()).User.Value
    $bin = "C:\`$Recycle.Bin\$sid"
    $itens = @(Get-ChildItem "$u\Downloads" -Filter 'Xcode_27.3_beta.xip' -File -ErrorAction SilentlyContinue) + @(Get-ChildItem "$la\FortniteGame\Saved\Demos" -Filter '*.replay' -File -ErrorAction SilentlyContinue)
    $antesI = @(Get-ChildItem -LiteralPath $bin -Force -Filter '$I*' -ErrorAction SilentlyContinue).Count
    $mb = [math]::Round((($itens | Measure-Object Length -Sum).Sum) / 1MB)
    "Para a Lixeira: $($itens.Count) arquivos, $mb MB"
    foreach ($i in $itens) {
        if ($DryRun) { "[DryRun] Lixeira: $($i.FullName)"; continue }
        [Microsoft.VisualBasic.FileIO.FileSystem]::DeleteFile($i.FullName, 'OnlyErrorDialogs', 'SendToRecycleBin')
        if (Test-Path -LiteralPath $i.FullName) { throw "Continua no lugar: $($i.FullName)" }
    }
    if (-not $DryRun) {
        $depoisI = @(Get-ChildItem -LiteralPath $bin -Force -Filter '$I*' -ErrorAction SilentlyContinue).Count
        "Entradas `$I na Lixeira: $antesI -> $depoisI (esperado +$($itens.Count))"
        if (($depoisI - $antesI) -lt $itens.Count) { throw 'Nem todos os itens apareceram na Lixeira.' }
    }
    "C: livre depois: $(Livre) GB (os itens da Lixeira so liberam espaco quando ela for esvaziada)"
} catch { $ok = $false; "ERRO: $($_.Exception.Message)" }
if ($ok) { "`nFIM OK" } else { "`nFIM ERRO" }
Stop-Transcript | Out-Null
