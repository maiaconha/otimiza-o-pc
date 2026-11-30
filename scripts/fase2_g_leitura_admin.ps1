# fase2_g_leitura_admin.ps1
# Frente (g) - Configuracoes do Windows. SOMENTE LEITURA: nao altera registro, servicos, energia, apps nem recursos.
# Precisa de administrador porque Get-MMAgent, Get-AppxProvisionedPackage, Get-WindowsOptionalFeature,
# bcdedit /enum, powercfg /requests e a pasta Prefetch so podem ser lidos elevados.
# Como rodar (a pessoa clica "Sim" no UAC):
#   Start-Process powershell.exe -Verb RunAs -ArgumentList '-NoProfile -ExecutionPolicy Bypass -File "C:\OtimizacaoPC\scripts\fase2_g_leitura_admin.ps1"'

$ErrorActionPreference = 'Continue'
$ts  = Get-Date -Format 'yyyyMMdd_HHmmss'
$log = "C:\OtimizacaoPC\logs\fase2_g_leitura_admin_$ts.log"
Start-Transcript -Path $log -Force | Out-Null
$ok = $true

function Secao([string]$t){ Write-Output ''; Write-Output ('=== ' + $t + ' ===') }

try {
    $id = [Security.Principal.WindowsIdentity]::GetCurrent()
    $isAdmin = (New-Object Security.Principal.WindowsPrincipal($id)).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    Write-Output "Usuario: $($id.Name) | Administrador: $isAdmin | PowerShell $($PSVersionTable.PSVersion)"
    if (-not $isAdmin) { throw 'Este script precisa ser executado como administrador (ele so le).' }

    Secao 'Compressao de memoria (Get-MMAgent)'
    try { Get-MMAgent -ErrorAction Stop | Format-List | Out-String -Width 200 | Write-Output } catch { Write-Output "Get-MMAgent falhou: $($_.Exception.Message)" }
    $mc = Get-Process -ErrorAction SilentlyContinue | Where-Object { $_.Name -match '^(Memory Compression|MemCompression)$' }
    if ($mc) { $mc | ForEach-Object { Write-Output ("Processo {0}: {1:N0} MB" -f $_.Name, ($_.WorkingSet64/1MB)) } } else { Write-Output 'Processo Memory Compression: ausente' }

    Secao 'Servicos ligados a desempenho (tipo de inicio)'
    foreach ($s in 'SysMain','FontCache','W32Time','WerSvc','WSearch','DiagTrack','DoSvc','GamingServices','GamingServicesNet','vmms','vmcompute','HvHost','hns') {
        $sv = Get-Service -Name $s -ErrorAction SilentlyContinue
        if ($sv) { Write-Output ("{0} | {1} | {2} | {3}" -f $sv.Name, $sv.StartType, $sv.Status, $sv.DisplayName) } else { Write-Output "$s | nao existe" }
    }

    Secao 'Prefetch'
    $pf = @(Get-ChildItem -Path 'C:\Windows\Prefetch' -Filter '*.pf' -ErrorAction SilentlyContinue)
    $ult = ($pf | Sort-Object LastWriteTime -Descending | Select-Object -First 1).LastWriteTime
    Write-Output ("Arquivos .pf: {0} | mais recente: {1}" -f $pf.Count, $ult)

    Secao 'Indice da pesquisa (Windows Search)'
    $idx = 'C:\ProgramData\Microsoft\Search\Data\Applications\Windows'
    if (Test-Path -LiteralPath $idx) {
        $soma = (Get-ChildItem -LiteralPath $idx -Recurse -File -Force -ErrorAction SilentlyContinue | Measure-Object Length -Sum).Sum
        Write-Output ("Tamanho do indice: {0:N0} MB" -f ($soma/1MB))
    } else { Write-Output 'Pasta do indice nao encontrada' }

    Secao 'Pacotes provisionados (Get-AppxProvisionedPackage -Online)'
    try {
        $prov = @(Get-AppxProvisionedPackage -Online -ErrorAction Stop | Sort-Object DisplayName)
        Write-Output "Total: $($prov.Count)"
        $prov | ForEach-Object { Write-Output ("{0} | {1} | {2}" -f $_.DisplayName, $_.Version, $_.PackageName) }
    } catch { Write-Output "Get-AppxProvisionedPackage falhou: $($_.Exception.Message)" }

    Secao 'Pacotes de todos os usuarios (nao-sistema)'
    try {
        $all = @(Get-AppxPackage -AllUsers -ErrorAction Stop | Where-Object { -not $_.IsFramework -and $_.SignatureKind -ne 'System' })
        $all | Sort-Object Name | ForEach-Object {
            $users = @($_.PackageUserInformation | ForEach-Object { "$($_.UserSecurityId.Username)=$($_.InstallState)" }) -join '; '
            Write-Output ("{0} | {1} | {2}" -f $_.Name, $_.Version, $users)
        }
    } catch { Write-Output "Get-AppxPackage -AllUsers falhou: $($_.Exception.Message)" }

    Secao 'Recursos opcionais (Hyper-V, VMP, WSL, Sandbox, Recall)'
    foreach ($f in 'Microsoft-Hyper-V-All','Microsoft-Hyper-V','Microsoft-Hyper-V-Hypervisor','Microsoft-Hyper-V-Services','VirtualMachinePlatform','HypervisorPlatform','Microsoft-Windows-Subsystem-Linux','Containers-DisposableClientVM','Containers','Recall') {
        try {
            $o = Get-WindowsOptionalFeature -Online -FeatureName $f -ErrorAction Stop
            if ($o) { Write-Output ("{0} | {1}" -f $o.FeatureName, $o.State) } else { Write-Output "$f | nao existe nesta build" }
        } catch { Write-Output "$f | nao existe ou falhou: $($_.Exception.Message)" }
    }

    Secao 'Maquinas virtuais do Hyper-V'
    if (Get-Command Get-VM -ErrorAction SilentlyContinue) {
        try {
            $vms = @(Get-VM -ErrorAction Stop)
            Write-Output "Total de VMs: $($vms.Count)"
            $vms | ForEach-Object { Write-Output ("{0} | {1} | RAM inicial {2:N0} MB" -f $_.Name, $_.State, ($_.MemoryStartup/1MB)) }
        } catch { Write-Output "Get-VM falhou: $($_.Exception.Message)" }
    } else { Write-Output 'Modulo Hyper-V (Get-VM) nao disponivel' }
    $vmdir = 'C:\ProgramData\Microsoft\Windows\Hyper-V\Virtual Machines'
    if (Test-Path -LiteralPath $vmdir) { Get-ChildItem -LiteralPath $vmdir -Force -ErrorAction SilentlyContinue | ForEach-Object { Write-Output ("  {0} | {1}" -f $_.Name, $_.LastWriteTime) } }

    Secao 'Inicializacao (bcdedit /enum {current}, so leitura)'
    $bcd = & bcdedit.exe /enum '{current}' 2>&1
    $bcd | ForEach-Object { Write-Output ("  " + $_) }
    $chaves = $bcd | Select-String -Pattern 'hypervisorlaunchtype|useplatformclock|useplatformtick|disabledynamictick|tscsyncpolicy|vsmlaunchtype|nx '
    Write-Output 'Resumo das chaves de interesse:'
    if ($chaves) { $chaves | ForEach-Object { Write-Output ("  " + $_.Line.Trim()) } } else { Write-Output '  nenhuma das chaves de interesse definida' }

    Secao 'VBS (Device Guard)'
    try {
        $dg = Get-CimInstance -Namespace 'root\Microsoft\Windows\DeviceGuard' -ClassName Win32_DeviceGuard -ErrorAction Stop
        Write-Output ("VirtualizationBasedSecurityStatus={0} | SecurityServicesRunning={1} | SecurityServicesConfigured={2}" -f $dg.VirtualizationBasedSecurityStatus, ($dg.SecurityServicesRunning -join ','), ($dg.SecurityServicesConfigured -join ','))
    } catch { Write-Output "Namespace DeviceGuard indisponivel (WMI danificado, ja conhecido): $($_.Exception.Message)" }
    $kg = 'HKLM:\SYSTEM\CurrentControlSet\Control\DeviceGuard\Scenarios\KeyGuard\Status'
    if (Test-Path $kg) { $p = Get-ItemProperty $kg; Write-Output ("IsSecureKernelRunning={0} KeyGuardEnabled={1} CredGuardEnabled={2}" -f $p.IsSecureKernelRunning, $p.KeyGuardEnabled, $p.CredGuardEnabled) }

    Secao 'Pedidos de energia ativos (powercfg /requests)'
    & powercfg.exe /requests 2>&1 | ForEach-Object { Write-Output ("  " + $_) }

    Secao 'TRIM (informacao para a frente c)'
    & fsutil.exe behavior query DisableDeleteNotify 2>&1 | ForEach-Object { Write-Output ("  " + $_) }

    Secao 'Manutencao automatica'
    $mk = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Schedule\Maintenance'
    if (Test-Path $mk) { $p = Get-ItemProperty $mk; Write-Output ("MaintenanceDisabled={0}" -f $p.MaintenanceDisabled) }
}
catch {
    $ok = $false
    Write-Output ("ERRO: " + $_.Exception.Message)
}
finally {
    Write-Output ''
    if ($ok) { Write-Output 'FIM OK' } else { Write-Output 'FIM ERRO' }
    Stop-Transcript | Out-Null
}
