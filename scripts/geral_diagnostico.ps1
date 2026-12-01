# Diagnostico geral do PC (SO LEITURA). Grava em medicoes\geral_diag_<data>.txt
$ErrorActionPreference = 'Continue'
$out = "C:\OtimizacaoPC\medicoes\geral_diag_$(Get-Date -Format yyyyMMdd_HHmmss).txt"
$linhas = New-Object System.Collections.Generic.List[string]
function Add-Linha([string]$txt) { $linhas.Add($txt) }
function Get-RegVal($caminho, $nome) { try { (Get-ItemProperty -Path $caminho -Name $nome -ErrorAction Stop).$nome } catch { '(nao definido)' } }

Add-Linha "=== Diagnostico geral $(Get-Date -Format s)"
$so = Get-CimInstance Win32_OperatingSystem
Add-Linha ("SO: {0} build {1}; ligado desde {2}" -f $so.Caption, $so.BuildNumber, $so.LastBootUpTime)
Add-Linha ("RAM: total {0:N1} GB, livre {1:N1} GB; commit {2:N1}/{3:N1} GB" -f ($so.TotalVisibleMemorySize/1MB), ($so.FreePhysicalMemory/1MB), (($so.TotalVirtualMemorySize-$so.FreeVirtualMemory)/1MB), ($so.TotalVirtualMemorySize/1MB))
$cpu = Get-CimInstance Win32_Processor
Add-Linha ("CPU: {0}; carga agora {1}%; clock atual {2} MHz de {3}" -f $cpu.Name.Trim(), $cpu.LoadPercentage, $cpu.CurrentClockSpeed, $cpu.MaxClockSpeed)
$bld = Get-Process longshot-builder, longshot, cl, clang, ninja -ErrorAction SilentlyContinue
Add-Linha ("Builds/jogos rodando: {0}" -f (($bld | ForEach-Object Name | Sort-Object -Unique) -join ', '))

Add-Linha "`n=== Energia"
Add-Linha ((powercfg /getactivescheme) -join ' ')
powercfg /list | Where-Object { $_ -match 'GUID' } | ForEach-Object { Add-Linha "  $_" }
foreach ($s in 'PROCTHROTTLEMIN','PROCTHROTTLEMAX','CPMINCORES','PERFBOOSTMODE') {
  $q = powercfg /q SCHEME_CURRENT SUB_PROCESSOR $s 2>$null | Select-String 'Current AC Power Setting Index'
  Add-Linha ("  {0}: {1}" -f $s, ($q -replace '.*: ',''))
}
$hib = Test-Path 'C:\hiberfil.sys'
Add-Linha ("Hibernacao: hiberfil.sys existe={0}; HiberbootEnabled(inicio rapido)={1}" -f $hib, (Get-RegVal 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Power' 'HiberbootEnabled'))

Add-Linha "`n=== Drivers AMD / chipset"
$prog = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*','HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*' -ErrorAction SilentlyContinue | Where-Object DisplayName
$prog | Where-Object { $_.DisplayName -match 'AMD|Chipset|Ryzen' } | ForEach-Object { Add-Linha ("  {0} {1}" -f $_.DisplayName, $_.DisplayVersion) }
Get-Service | Where-Object { $_.Name -match '^amd|^AMD' } | ForEach-Object { Add-Linha ("  servico {0} = {1}/{2}" -f $_.Name, $_.Status, $_.StartType) }
Get-CimInstance Win32_VideoController | ForEach-Object { Add-Linha ("  Video: {0} status {1} driver {2}" -f $_.Name, $_.Status, $_.DriverVersion) }
Add-Linha ("  BIOS: {0}; placa {1}" -f (Get-CimInstance Win32_BIOS).SMBIOSBIOSVersion, (Get-CimInstance Win32_BaseBoard).Product)
Get-CimInstance Win32_PhysicalMemory | ForEach-Object { Add-Linha ("  RAM pente {0}: {1} GB a {2} MHz" -f $_.BankLabel, ($_.Capacity/1GB), $_.ConfiguredClockSpeed) }

Add-Linha "`n=== Runtimes (ports e emuladores)"
$prog | Where-Object { $_.DisplayName -match 'Visual C\+\+|DirectX|Vulkan|\.NET (Desktop )?Runtime|OpenAL' } | Sort-Object DisplayName | ForEach-Object { Add-Linha ("  {0} {1}" -f $_.DisplayName, $_.DisplayVersion) }
Add-Linha ("  vulkan-1.dll: {0}" -f (Test-Path 'C:\Windows\System32\vulkan-1.dll'))

Add-Linha "`n=== Jogos e graficos (registro)"
Add-Linha ("  Game Mode (AutoGameModeEnabled): {0}" -f (Get-RegVal 'HKCU:\Software\Microsoft\GameBar' 'AutoGameModeEnabled'))
Add-Linha ("  Gravacao em segundo plano (AppCaptureEnabled): {0}" -f (Get-RegVal 'HKCU:\Software\Microsoft\Windows\CurrentVersion\GameDVR' 'AppCaptureEnabled'))
Add-Linha ("  GameDVR_Enabled: {0}" -f (Get-RegVal 'HKCU:\System\GameConfigStore' 'GameDVR_Enabled'))
Add-Linha ("  HAGS (HwSchMode): {0}" -f (Get-RegVal 'HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers' 'HwSchMode'))
Add-Linha ("  MPO (OverlayTestMode): {0}" -f (Get-RegVal 'HKLM:\SOFTWARE\Microsoft\Windows\Dwm' 'OverlayTestMode'))
Add-Linha ("  Efeitos visuais (VisualFXSetting): {0}" -f (Get-RegVal 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects' 'VisualFXSetting'))
Add-Linha ("  Transparencia: {0}" -f (Get-RegVal 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize' 'EnableTransparency'))
Add-Linha ("  Apps em segundo plano (GlobalUserDisabled): {0}" -f (Get-RegVal 'HKCU:\Software\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications' 'GlobalUserDisabled'))
Add-Linha ("  Otimizacao de entrega (DownloadMode): {0}" -f (Get-RegVal 'Registry::HKEY_USERS\S-1-5-20\Software\Microsoft\Windows\CurrentVersion\DeliveryOptimization\Settings' 'DownloadMode'))
try { $dg = Get-CimInstance -Namespace root\Microsoft\Windows\DeviceGuard -ClassName Win32_DeviceGuard -ErrorAction Stop; Add-Linha ("  VBS status: {0} (0=desligado, 2=rodando); servicos rodando: {1}" -f $dg.VirtualizationBasedSecurityStatus, ($dg.SecurityServicesRunning -join ',')) } catch { Add-Linha '  VBS: classe indisponivel' }
Add-Linha ("  HVCI (registro): {0}" -f (Get-RegVal 'HKLM:\SYSTEM\CurrentControlSet\Control\DeviceGuard\Scenarios\HypervisorEnforcedCodeIntegrity' 'Enabled'))
$hv = (Get-CimInstance Win32_ComputerSystem).HypervisorPresent
Add-Linha ("  Hypervisor ativo: {0}" -f $hv)

Add-Linha "`n=== Disco"
[IO.DriveInfo]::GetDrives() | Where-Object IsReady | ForEach-Object { Add-Linha ("  {0} {1:N1} GB livres de {2:N1} GB ({3})" -f $_.Name, ($_.AvailableFreeSpace/1GB), ($_.TotalSize/1GB), $_.DriveFormat) }
Get-CimInstance Win32_DiskDrive | ForEach-Object { Add-Linha ("  Disco: {0} {1:N0} GB status {2}" -f $_.Model, ($_.Size/1GB), $_.Status) }
Add-Linha ("  TRIM (DisableDeleteNotify): {0}" -f ((fsutil behavior query DisableDeleteNotify 2>$null) -join ' | '))
Get-CimInstance Win32_PageFileUsage | ForEach-Object { Add-Linha ("  Paginacao {0}: tamanho {1} MB, uso atual {2} MB, pico {3} MB" -f $_.Name, $_.AllocatedBaseSize, $_.CurrentUsage, $_.PeakUsage) }
Get-CimInstance Win32_PageFileSetting | ForEach-Object { Add-Linha ("  Config paginacao {0}: inicial {1} max {2}" -f $_.Name, $_.InitialSize, $_.MaximumSize) }
Add-Linha ("  Paginacao automatica: {0}" -f (Get-CimInstance Win32_ComputerSystem).AutomaticManagedPagefile)
foreach ($p in 'C:\hiberfil.sys','C:\Windows.old','C:\Windows\SoftwareDistribution\Download') { if (Test-Path $p) { $sz = if ((Get-Item $p -Force).PSIsContainer) { (Get-ChildItem $p -Recurse -File -Force -ErrorAction SilentlyContinue | Measure-Object Length -Sum).Sum } else { (Get-Item $p -Force).Length }; Add-Linha ("  {0}: {1:N2} GB" -f $p, ($sz/1GB)) } }
foreach ($svc in 'SysMain','WSearch','DiagTrack','DoSvc','wuauserv','Spooler','WerSvc','XblAuthManager','XboxGipSvc','GamingServices','HvHost','vmcompute') { $o = Get-Service $svc -ErrorAction SilentlyContinue; if ($o) { Add-Linha ("  servico {0}: {1}/{2}" -f $svc, $o.Status, $o.StartType) } }

Add-Linha "`n=== Inicializacao (Run + pasta Inicializar)"
$aprov = @{}
foreach ($k in 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run','HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run','HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\StartupFolder') {
  $it = Get-Item $k -ErrorAction SilentlyContinue; if ($it) { foreach ($n in $it.GetValueNames()) { $b = $it.GetValue($n); $aprov[$n] = if ($b -and $b[0] -eq 3) { 'DESLIGADO' } else { 'ligado' } } } }
foreach ($k in 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run','HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run','HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Run') {
  $it = Get-Item $k -ErrorAction SilentlyContinue; if ($it) { foreach ($n in $it.GetValueNames()) { $st = if ($aprov.ContainsKey($n)) { $aprov[$n] } else { 'ligado' }; $v = [string]$it.GetValue($n); Add-Linha ("  [{0}] {1} = {2}" -f $st, $n, $v.Substring(0, [Math]::Min(110, $v.Length))) } } }
foreach ($d in "$env:APPDATA\Microsoft\Windows\Start Menu\Programs\Startup", "$env:ProgramData\Microsoft\Windows\Start Menu\Programs\StartUp") { Get-ChildItem $d -File -ErrorAction SilentlyContinue | Where-Object Name -ne 'desktop.ini' | ForEach-Object { $st = if ($aprov.ContainsKey($_.Name)) { $aprov[$_.Name] } else { 'ligado' }; Add-Linha ("  [{0}] pasta: {1}" -f $st, $_.Name) } }

Add-Linha "`n=== Tarefas agendadas fora da Microsoft (ativas)"
Get-ScheduledTask -ErrorAction SilentlyContinue | Where-Object { $_.TaskPath -notlike '\Microsoft\*' -and $_.State -ne 'Disabled' } | ForEach-Object {
  $gat = ($_.Triggers | ForEach-Object { $_.CimClass.CimClassName -replace 'MSFT_Task','' -replace 'Trigger','' }) -join ','
  Add-Linha ("  {0}{1} [{2}]" -f $_.TaskPath, $_.TaskName, $gat) }

Add-Linha "`n=== Servicos de terceiros automaticos"
Get-CimInstance Win32_Service -Filter "StartMode='Auto'" | Where-Object { $_.PathName -and $_.PathName -notmatch '(?i)\\Windows\\(system32|SysWOW64|Microsoft\.NET|servicing)\\|svchost' } | ForEach-Object { Add-Linha ("  {0} ({1}) {2}" -f $_.Name, $_.State, $_.PathName.Substring(0, [Math]::Min(90, $_.PathName.Length))) }

Add-Linha "`n=== Processos que mais usam RAM agora"
Get-Process | Group-Object ProcessName | ForEach-Object { [pscustomobject]@{ N = $_.Name; MB = [int](($_.Group | Measure-Object WorkingSet64 -Sum).Sum/1MB); Q = $_.Count } } | Sort-Object MB -Descending | Select-Object -First 18 | ForEach-Object { Add-Linha ("  {0,-34} {1,6} MB ({2} proc)" -f $_.N, $_.MB, $_.Q) }
Add-Linha ("Total de processos: {0}" -f (Get-Process).Count)

[IO.File]::WriteAllLines($out, $linhas, (New-Object Text.UTF8Encoding $true))
$linhas
"Salvo em $out"
"FIM OK"
