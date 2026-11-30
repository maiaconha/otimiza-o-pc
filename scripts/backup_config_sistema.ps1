# Backup das configuracoes do sistema (pequeno, so leitura da origem). Destino: <backup>\Configuracoes do sistema
param([string]$Destino = 'D:\BACKUP antes de formatar 2026-11-12\Configuracoes do sistema')
$ts = Get-Date -Format 'yyyyMMdd_HHmmss'
Start-Transcript -Path "C:\OtimizacaoPC\logs\backup_config_sistema_$ts.log" -Force | Out-Null
$ok = $true
$U = 'C:\Users\Admin'
function Pasta($n) { $p = Join-Path $Destino $n; New-Item -ItemType Directory -Force $p | Out-Null; $p }
function RegExp($chave, $arq) { $ErrorActionPreference = 'Continue'; & reg.exe export $chave (Join-Path (Pasta 'Registro (referencia)') $arq) /y 2>$null | Out-Null; "  reg {0}: {1}" -f $chave, $(if ($LASTEXITCODE -eq 0) { 'ok' } else { "falhou ($LASTEXITCODE)" }) }
function Cop($o, $d) { if (Test-Path -LiteralPath $o) { $ErrorActionPreference = 'Continue'; $r = & robocopy.exe $o (Join-Path $Destino $d) /E /XJ /R:1 /W:1 /NFL /NDL /NJH /NP 2>$null; "  {0} -> {1}: codigo {2}" -f $o, $d, $LASTEXITCODE } else { "  nao existe: $o" } }
try {
    New-Item -ItemType Directory -Force $Destino | Out-Null
    "--- Personalizacao ---"
    $wp = (Get-ItemProperty 'HKCU:\Control Panel\Desktop').WallPaper
    if ($wp -and (Test-Path -LiteralPath $wp)) { Copy-Item -LiteralPath $wp (Join-Path (Pasta 'Personalizacao') ("papel de parede" + [IO.Path]::GetExtension($wp))) -Force; "  papel de parede: $wp" }
    Cop "$env:APPDATA\Microsoft\Windows\Themes" 'Personalizacao\Themes'
    Cop "$env:APPDATA\Microsoft\Internet Explorer\Quick Launch\User Pinned\TaskBar" 'Personalizacao\Barra de tarefas (atalhos fixados)'
    Cop "$env:LOCALAPPDATA\Packages\Microsoft.Windows.StartMenuExperienceHost_cw5n1h2txyewy\LocalState" 'Personalizacao\Menu Iniciar (start2.bin)'
    Cop "$env:LOCALAPPDATA\Microsoft\Windows\Fonts" 'Personalizacao\Fontes instaladas por voce'
    Cop "$env:APPDATA\Microsoft\Windows\Start Menu\Programs\Startup" 'Personalizacao\Inicializar com o Windows'
    "--- Registro (para consulta; NAO importar inteiro num Windows novo) ---"
    RegExp 'HKCU\Control Panel' 'Painel de Controle (mouse, teclado, cores).reg'
    RegExp 'HKCU\Keyboard Layout' 'Layout do teclado.reg'
    RegExp 'HKCU\Environment' 'Variaveis de ambiente do usuario.reg'
    RegExp 'HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' 'Opcoes do Explorer.reg'
    RegExp 'HKCU\Software\Microsoft\Windows\CurrentVersion\Run' 'Programas que iniciam com o Windows.reg'
    RegExp 'HKCU\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize' 'Tema claro-escuro e transparencia.reg'
    "--- Rede e sistema ---"
    $r = Pasta 'Rede e sistema'
    Copy-Item "$env:SystemRoot\System32\drivers\etc\hosts" "$r\hosts" -Force; "  hosts: ok"
    $ErrorActionPreference = 'Continue'
    & netsh.exe wlan export profile folder="$r" 2>$null | Out-Null; "  perfis Wi-Fi: " + @(Get-ChildItem $r -Filter '*.xml').Count + " (sem senha)"
    & ipconfig.exe /all 2>$null | Out-File "$r\ipconfig.txt" -Encoding UTF8
    & powercfg.exe /list 2>$null | Out-File "$r\planos de energia.txt" -Encoding UTF8
    $g = ([regex]::Match((& powercfg.exe /getactivescheme 2>$null) -join ' ', '([0-9a-f-]{36})')).Groups[1].Value
    if ($g) { & powercfg.exe /export "$r\plano de energia ativo.pow" $g 2>$null | Out-Null; "  plano de energia ativo exportado: " + (Test-Path "$r\plano de energia ativo.pow") }
    & systeminfo.exe 2>$null | Out-File "$r\systeminfo.txt" -Encoding UTF8
    Get-CimInstance Win32_PnPSignedDriver -ErrorAction SilentlyContinue | Where-Object DriverProviderName -notmatch 'Microsoft' | Select-Object DeviceName, DriverProviderName, DriverVersion, InfName | Sort-Object DeviceName | Format-Table -AutoSize | Out-String -Width 250 | Out-File "$r\drivers (fabricantes).txt" -Encoding UTF8
    "  ipconfig, systeminfo, drivers: ok"
    $ErrorActionPreference = 'Stop'
    "--- Apps ---"
    Cop "$env:LOCALAPPDATA\AMD\CN" 'Apps\AMD Adrenalin (config)'
    Cop "$env:APPDATA\Microsoft\Windows\Recent\AutomaticDestinations" 'Apps\Listas de atalhos recentes'
    "`nTamanho: {0:N1} MB   D: livre {1:N2} GB" -f ((Get-ChildItem $Destino -Recurse -Force -File | Measure-Object Length -Sum).Sum / 1MB), ((New-Object IO.DriveInfo 'D').AvailableFreeSpace / 1GB)
} catch { "ERRO: $($_.Exception.Message)"; $ok = $false }
if ($ok) { "`nFIM OK" } else { "`nFIM ERRO" }
Stop-Transcript | Out-Null
