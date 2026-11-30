# Limpeza do SSD, parte 2 (sem administrador). Aprovado pela pessoa em 2026-11-13.
# Jogos na biblioteca C:\SteamLibrary, que a Steam esqueceu (nao esta em libraryfolders.vdf), por isso nao da para desinstalar pela Steam.
# As pastas e os manifestos vao para a Lixeira, conferindo as entradas $I. Vampire Survivors fica.
# Saves ja copiados em backups\saves_20261113_164913 (Fear & Hunger, Spelunky 2); DELTARUNE salva em %LOCALAPPDATA%\DELTARUNE (nao mexido).
param([switch]$DryRun)
$raiz = 'C:\OtimizacaoPC'
Start-Transcript -Path "$raiz\logs\limpeza_ssd_parte2_$(Get-Date -Format yyyyMMdd_HHmmss).log" -Force | Out-Null
$ok = $true
function Livre { [math]::Round((Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='C:'").FreeSpace / 1GB, 2) }
try {
    Add-Type -AssemblyName Microsoft.VisualBasic
    $lib = 'C:\SteamLibrary\steamapps'
    $jogos = @{ 'Fear & Hunger' = 1002300; 'Fatum Betula' = 1281270; 'DELTARUNE' = 1671210; 'Speedrunners 2 King of Speed' = 3183760; 'Spelunky 2' = 418530 }
    $itens = foreach ($k in $jogos.Keys) {
        $p = "$lib\common\$k"; if (Test-Path -LiteralPath $p) { Get-Item -LiteralPath $p }
        $m = "$lib\appmanifest_$($jogos[$k]).acf"; if (Test-Path -LiteralPath $m) { Get-Item -LiteralPath $m }
    }
    $sid = ([Security.Principal.WindowsIdentity]::GetCurrent()).User.Value
    $bin = "C:\`$Recycle.Bin\$sid"
    $antesI = @(Get-ChildItem -LiteralPath $bin -Force -Filter '$I*' -ErrorAction SilentlyContinue).Count
    "C: livre antes: $(Livre) GB | itens: $(@($itens).Count)"
    foreach ($i in $itens) {
        if ($DryRun) { "[DryRun] Lixeira: $($i.FullName)"; continue }
        if ($i.PSIsContainer) { [Microsoft.VisualBasic.FileIO.FileSystem]::DeleteDirectory($i.FullName, 'OnlyErrorDialogs', 'SendToRecycleBin') }
        else { [Microsoft.VisualBasic.FileIO.FileSystem]::DeleteFile($i.FullName, 'OnlyErrorDialogs', 'SendToRecycleBin') }
        if (Test-Path -LiteralPath $i.FullName) { throw "Continua no lugar: $($i.FullName)" }
        "Lixeira: $($i.FullName)"
    }
    if (-not $DryRun) {
        $depoisI = @(Get-ChildItem -LiteralPath $bin -Force -Filter '$I*' -ErrorAction SilentlyContinue).Count
        "Entradas `$I: $antesI -> $depoisI (esperado +$(@($itens).Count))"
        if (($depoisI - $antesI) -lt @($itens).Count) { throw 'Nem todos os itens apareceram na Lixeira.' }
    }
    "C: livre depois: $(Livre) GB (libera de verdade ao esvaziar a Lixeira)"
} catch { $ok = $false; "ERRO: $($_.Exception.Message)" }
if ($ok) { "`nFIM OK" } else { "`nFIM ERRO" }
Stop-Transcript | Out-Null
