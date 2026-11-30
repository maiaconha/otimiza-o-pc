# FASE 0 - inventario. SOMENTE LEITURA: nao altera nada no sistema.
$ts = Get-Date -Format 'yyyyMMdd_HHmmss'
Start-Transcript -Path "C:\OtimizacaoPC\logs\fase0_inventario_$ts.log" -Force | Out-Null
$script:erros = 0

function Secao([string]$Titulo, [scriptblock]$Bloco) {
    "`n=== $Titulo ==="
    try { & $Bloco } catch { $script:erros++; "ERRO em ${Titulo}: $($_.Exception.Message)" }
}

# Le o HKCU real via WMI, para nao cair na copia virtual de um app empacotado.
function HkcuReal([string]$Chave, [string]$Valor, [string]$Tipo = 'DWORD') {
    $metodo = if ($Tipo -eq 'DWORD') { 'GetDWORDValue' } else { 'GetStringValue' }
    $r = Invoke-CimMethod -Namespace root/default -ClassName StdRegProv -MethodName $metodo -Arguments @{ hDefKey = [uint32]2147483649; sSubKeyName = $Chave; sValueName = $Valor }
    if ($r.ReturnValue -ne 0) { return '(nao definido)' }
    if ($Tipo -eq 'DWORD') { return $r.uValue }
    return $r.sValue
}

function HklmValor([string]$Chave, [string]$Valor) {
    try { (Get-ItemProperty -Path $Chave -Name $Valor -ErrorAction Stop).$Valor } catch { '(nao definido)' }
}

Secao 'WINDOWS' {
    $cv = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion'
    $os = Get-CimInstance Win32_OperatingSystem
    "Produto: $($os.Caption) | Edicao: $($cv.EditionID) | Arquitetura: $($os.OSArchitecture)"
    "DisplayVersion: $($cv.DisplayVersion) | Build: $($cv.CurrentBuild).$($cv.UBR)"
    "Branch: $($cv.BuildBranch) | Lab: $($cv.BuildLabEx)"
    "Instalado em: $($os.InstallDate) | Ultimo boot: $($os.LastBootUpTime)"
    "Inicializacao rapida (HiberbootEnabled): " + (HklmValor 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Power' 'HiberbootEnabled')
    $si = 'HKLM:\SOFTWARE\Microsoft\WindowsSelfHost\Applicability'
    if (Test-Path $si) {
        "Insider (Applicability):"
        (Get-ItemProperty $si | Select-Object BranchName, Ring, ContentType, EnablePreviewBuilds | Format-List | Out-String).Trim()
    } else { "Insider: chave WindowsSelfHost\Applicability nao existe" }
    $sel = 'HKLM:\SOFTWARE\Microsoft\WindowsSelfHost\UI\Selection'
    if (Test-Path $sel) { (Get-ItemProperty $sel | Select-Object UIBranch, UIContentType, UIRing | Format-List | Out-String).Trim() }
    "Bypass de requisitos: LabConfig existe=$(Test-Path 'HKLM:\SYSTEM\Setup\LabConfig') | AllowUpgradesWithUnsupportedTPMOrCPU=" + (HklmValor 'HKLM:\SYSTEM\Setup\MoSetup' 'AllowUpgradesWithUnsupportedTPMOrCPU')
    "Ultimas atualizacoes (Get-HotFix):"
    Get-HotFix | Sort-Object InstalledOn -Descending | Select-Object -First 6 HotFixID, Description, InstalledOn | Format-Table -AutoSize | Out-String
    try {
        $au = (New-Object -ComObject Microsoft.Update.AutoUpdate).Results
        "Windows Update - ultima busca OK: $($au.LastSearchSuccessDate) | ultima instalacao OK: $($au.LastInstallationSuccessDate)"
    } catch { "Windows Update: nao foi possivel ler ($($_.Exception.Message))" }
}

Secao 'PLACA-MAE E BIOS' {
    $b = Get-CimInstance Win32_BaseBoard
    $bi = Get-CimInstance Win32_BIOS
    $cs = Get-CimInstance Win32_ComputerSystem
    "Placa: $($b.Manufacturer) $($b.Product) rev $($b.Version)"
    "BIOS: $($bi.Manufacturer) versao $($bi.SMBIOSBIOSVersion) data $($bi.ReleaseDate)"
    "Sistema: $($cs.Manufacturer) $($cs.Model)"
}

Secao 'CPU' {
    Get-CimInstance Win32_Processor | Select-Object Name, NumberOfCores, NumberOfLogicalProcessors, MaxClockSpeed, CurrentClockSpeed, SocketDesignation, L2CacheSize, L3CacheSize, VirtualizationFirmwareEnabled | Format-List | Out-String
}

Secao 'GPU' {
    Get-CimInstance Win32_VideoController | Select-Object Name, PNPDeviceID, DriverVersion, DriverDate, CurrentHorizontalResolution, CurrentVerticalResolution, CurrentRefreshRate, MaxRefreshRate, Status | Format-List | Out-String
    Get-ChildItem 'HKLM:\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}' -ErrorAction SilentlyContinue |
        Where-Object { $_.PSChildName -match '^\d{4}$' } | ForEach-Object {
            $p = Get-ItemProperty $_.PSPath -ErrorAction SilentlyContinue
            if ($p.DriverDesc) {
                $vram = $p.'HardwareInformation.qwMemorySize'
                $gb = if ($vram) { [math]::Round([double]$vram / 1GB, 1) } else { '?' }
                "$($_.PSChildName): $($p.DriverDesc) | VRAM=$gb GB | Radeon Software=$($p.RadeonSoftwareVersion) | Driver=$($p.DriverVersion) | Data=$($p.DriverDate)"
            }
        }
    "Agendamento de GPU por hardware (HwSchMode: 2=ligado, 1=desligado): " + (HklmValor 'HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers' 'HwSchMode')
}

Secao 'RAM' {
    Get-CimInstance Win32_PhysicalMemory | Select-Object DeviceLocator, BankLabel, @{n = 'GB'; e = { [math]::Round($_.Capacity / 1GB, 1) } }, Speed, ConfiguredClockSpeed, Manufacturer, PartNumber, SMBIOSMemoryType, ConfiguredVoltage | Format-Table -AutoSize | Out-String -Width 220
    $arr = Get-CimInstance Win32_PhysicalMemoryArray
    "Slots na placa: $($arr.MemoryDevices) | Maximo suportado: $([math]::Round($arr.MaxCapacityEx / 1MB)) GB"
}

Secao 'DISCOS' {
    Get-PhysicalDisk | Select-Object DeviceId, FriendlyName, MediaType, BusType, SpindleSpeed, @{n = 'GB'; e = { [math]::Round($_.Size / 1GB) } }, HealthStatus | Format-Table -AutoSize | Out-String -Width 220
    Get-Partition | Where-Object DriveLetter | Select-Object DiskNumber, DriveLetter, @{n = 'GB'; e = { [math]::Round($_.Size / 1GB) } } | Format-Table -AutoSize | Out-String
    Get-Volume | Where-Object DriveLetter | Select-Object DriveLetter, FileSystemLabel, FileSystem, @{n = 'TotalGB'; e = { [math]::Round($_.Size / 1GB, 1) } }, @{n = 'LivreGB'; e = { [math]::Round($_.SizeRemaining / 1GB, 1) } }, @{n = 'LivrePct'; e = { if ($_.Size) { [math]::Round(100 * $_.SizeRemaining / $_.Size, 1) } } } | Format-Table -AutoSize | Out-String
    "Windows em: $env:SystemDrive"
}

Secao 'FORTNITE' {
    $dat = 'C:\ProgramData\Epic\UnrealEngineLauncher\LauncherInstalled.dat'
    if (Test-Path $dat) {
        (Get-Content $dat -Raw | ConvertFrom-Json).InstallationList | Select-Object AppName, InstallLocation, AppVersion | Format-List | Out-String
    } else { "LauncherInstalled.dat nao encontrado" }
    $ini = Join-Path $env:LOCALAPPDATA 'FortniteGame\Saved\Config\WindowsClient\GameUserSettings.ini'
    "GameUserSettings.ini existe: $(Test-Path $ini)"
    $dem = Join-Path $env:LOCALAPPDATA 'FortniteGame\Saved\Demos'
    if (Test-Path $dem) {
        "Replays gravados:"
        Get-ChildItem $dem -Filter *.replay | Sort-Object LastWriteTime -Descending | Select-Object -First 8 Name, @{n = 'MB'; e = { [math]::Round($_.Length / 1MB, 1) } }, LastWriteTime | Format-Table -AutoSize | Out-String -Width 180
    } else { "Pasta de replays nao existe" }
}

Secao 'MONITOR' {
    Get-CimInstance -Namespace root\wmi -ClassName WmiMonitorID -ErrorAction Stop | ForEach-Object {
        $nome = -join ($_.UserFriendlyName | Where-Object { $_ } | ForEach-Object { [char]$_ })
        $fab = -join ($_.ManufacturerName | Where-Object { $_ } | ForEach-Object { [char]$_ })
        "Monitor: $fab $nome (fabricado em $($_.YearOfManufacture))"
    }
    "Modos com maior resolucao e taxa:"
    Get-CimInstance -Namespace root\wmi -ClassName WmiMonitorListedSupportedSourceModes -ErrorAction Stop | ForEach-Object {
        $_.MonitorSourceModes | ForEach-Object {
            $den = [math]::Max(1, [double]$_.VerticalRefreshRateDenominator)
            [pscustomobject]@{ Largura = [int]$_.HorizontalActivePixels; Altura = [int]$_.VerticalActivePixels; Hz = [math]::Round([double]$_.VerticalRefreshRateNumerator / $den, 2) }
        }
    } | Sort-Object Largura, Altura, Hz -Descending -Unique | Select-Object -First 8 | Format-Table -AutoSize | Out-String
}

Secao 'PLANO DE ENERGIA' {
    Get-CimInstance -Namespace root\cimv2\power -ClassName Win32_PowerPlan | Select-Object ElementName, IsActive | Format-Table -AutoSize | Out-String
}

Secao 'ARQUIVO DE PAGINACAO' {
    "Gerenciado pelo sistema: $((Get-CimInstance Win32_ComputerSystem).AutomaticManagedPagefile)"
    Get-CimInstance Win32_PageFileUsage | Select-Object Name, AllocatedBaseSize, CurrentUsage, PeakUsage | Format-Table -AutoSize | Out-String
}

Secao 'MODO DE JOGO E GAME BAR (HKCU real, via WMI)' {
    "AutoGameModeEnabled: " + (HkcuReal 'Software\Microsoft\GameBar' 'AutoGameModeEnabled')
    "AllowAutoGameMode: " + (HkcuReal 'Software\Microsoft\GameBar' 'AllowAutoGameMode')
    "AppCaptureEnabled: " + (HkcuReal 'Software\Microsoft\Windows\CurrentVersion\GameDVR' 'AppCaptureEnabled')
    "HistoricalCaptureEnabled (gravar em segundo plano): " + (HkcuReal 'Software\Microsoft\Windows\CurrentVersion\GameDVR' 'HistoricalCaptureEnabled')
    "GameDVR_Enabled: " + (HkcuReal 'System\GameConfigStore' 'GameDVR_Enabled')
    "Politica AllowGameDVR (HKLM): " + (HklmValor 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\GameDVR' 'AllowGameDVR')
}

Secao 'INTEGRIDADE DE MEMORIA / VBS (so leitura)' {
    $dg = Get-CimInstance -Namespace root\Microsoft\Windows\DeviceGuard -ClassName Win32_DeviceGuard -ErrorAction Stop
    "VBS (0=desligado, 1=habilitado sem rodar, 2=rodando): $($dg.VirtualizationBasedSecurityStatus)"
    "Servicos rodando (2=Integridade de memoria): $($dg.SecurityServicesRunning -join ',')"
    "HVCI Enabled no registro: " + (HklmValor 'HKLM:\SYSTEM\CurrentControlSet\Control\DeviceGuard\Scenarios\HypervisorEnforcedCodeIntegrity' 'Enabled')
}

Secao 'ANTIVIRUS REGISTRADOS (so leitura)' {
    Get-CimInstance -Namespace root\SecurityCenter2 -ClassName AntiVirusProduct -ErrorAction Stop | Select-Object displayName, productState | Format-Table -AutoSize | Out-String
}

Secao 'REDE' {
    Get-NetAdapter | Where-Object Status -eq 'Up' | Select-Object Name, InterfaceDescription, LinkSpeed, PhysicalMediaType, DriverVersion | Format-Table -AutoSize | Out-String -Width 220
}

if ($script:erros -eq 0) { "`nFIM OK" } else { "`nFIM ERRO ($script:erros secoes com erro)" }
Stop-Transcript | Out-Null
