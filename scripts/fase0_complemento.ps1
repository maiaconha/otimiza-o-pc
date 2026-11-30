# FASE 0 - complemento. SOMENTE LEITURA. Investiga a saude do WMI e le, sem depender dele, o que o inventario nao conseguiu.
$ts = Get-Date -Format 'yyyyMMdd_HHmmss'
Start-Transcript -Path "C:\OtimizacaoPC\logs\fase0_complemento_$ts.log" -Force | Out-Null
$script:erros = 0

function Secao([string]$Titulo, [scriptblock]$Bloco) {
    "`n=== $Titulo ==="
    try { & $Bloco } catch { $script:erros++; "ERRO em ${Titulo}: $($_.Exception.Message)" }
}

function Valor([string]$Chave, [string]$Nome) {
    try { (Get-ItemProperty -Path $Chave -Name $Nome -ErrorAction Stop).$Nome } catch { '(nao definido)' }
}

Secao 'NIVEL DE INTEGRIDADE DO PROCESSO' {
    whoami /groups | Select-String 'S-1-16-' | ForEach-Object { $_.Line.Trim() }
}

Secao 'WMI: SAUDE' {
    "Servico Winmgmt: $((Get-Service Winmgmt).Status)"
    "Namespaces em root: " + ((Get-CimInstance -Namespace root -ClassName __NAMESPACE).Name -join ', ')
    $testes = @(
        @('root/cimv2', 'Win32_Process'),
        @('root/cimv2', 'Win32_DiskDrive'),
        @('root/default', 'StdRegProv'),
        @('root/cimv2', 'StdRegProv'),
        @('root/wmi', 'WmiMonitorID'),
        @('root/Microsoft/Windows/Storage', 'MSFT_PhysicalDisk'),
        @('root/StandardCimv2', 'MSFT_NetAdapter'),
        @('root/cimv2/power', 'Win32_PowerPlan'),
        @('root/Microsoft/Windows/DeviceGuard', 'Win32_DeviceGuard'),
        @('root/SecurityCenter2', 'AntiVirusProduct')
    )
    foreach ($t in $testes) {
        try { Get-CimClass -Namespace $t[0] -ClassName $t[1] -ErrorAction Stop | Out-Null; "OK    $($t[0]) : $($t[1])" }
        catch { "FALTA $($t[0]) : $($t[1]) -> $($_.Exception.Message)" }
    }
    "Arquivos do repositorio:"
    Get-ChildItem 'C:\Windows\System32\wbem\Repository' -ErrorAction SilentlyContinue | Select-Object Name, @{n = 'MB'; e = { [math]::Round($_.Length / 1MB, 1) } }, LastWriteTime | Format-Table -AutoSize | Out-String
    foreach ($a in 'stdprov.dll', 'regevent.mof', 'storagewmi.mof', 'wmi.mof', 'NetAdapterCim.dll', 'cimwin32.dll') {
        "$a existe em wbem: $(Test-Path (Join-Path 'C:\Windows\System32\wbem' $a))"
    }
    "Eventos recentes do WMI no log de Aplicativo:"
    Get-WinEvent -FilterHashtable @{ LogName = 'Application'; ProviderName = 'Microsoft-Windows-WMI' } -MaxEvents 6 -ErrorAction SilentlyContinue | Select-Object TimeCreated, Id, LevelDisplayName, @{n = 'Msg'; e = { ($_.Message -replace '\s+', ' ').Substring(0, [math]::Min(160, $_.Message.Length)) } } | Format-Table -AutoSize -Wrap | Out-String -Width 220
}

Secao 'WINDOWS UPDATE: HISTORICO' {
    $q = (New-Object -ComObject Microsoft.Update.Session).CreateUpdateSearcher()
    $n = $q.GetTotalHistoryCount()
    "Total de entradas: $n (ResultCode: 2=sucesso, 3=sucesso com erros, 4=falha, 5=abortado)"
    $hist = @($q.QueryHistory(0, [math]::Min($n, 120)))
    "Mais recentes:"
    $hist | Select-Object -First 12 @{n = 'Data'; e = { $_.Date.ToString('yyyy-MM-dd') } }, @{n = 'Res'; e = { $_.ResultCode } }, @{n = 'Titulo'; e = { $_.Title } } | Format-Table -AutoSize | Out-String -Width 220
    "Atualizacoes do proprio Windows (cumulativas, compilacoes, Insider):"
    $hist | Where-Object { $_.Title -match 'Cumul|Compila|Build|Insider|Windows 11|KB50' -and $_.Title -notmatch 'Defender|Definition|Intelig|Malicious|Remo..o de Software' } | Select-Object -First 15 @{n = 'Data'; e = { $_.Date.ToString('yyyy-MM-dd') } }, @{n = 'Res'; e = { $_.ResultCode } }, @{n = 'Titulo'; e = { $_.Title } } | Format-Table -AutoSize | Out-String -Width 220
}

Secao 'DISCOS (sem o modulo Storage)' {
    Get-CimInstance Win32_DiskDrive | Select-Object Index, Model, InterfaceType, @{n = 'GB'; e = { [math]::Round($_.Size / 1GB) } }, Status, FirmwareRevision | Format-Table -AutoSize | Out-String -Width 200
    Add-Type -TypeDefinition @'
using System; using System.Runtime.InteropServices; using Microsoft.Win32.SafeHandles;
public static class Disco {
  [StructLayout(LayoutKind.Sequential)] struct QUERY { public int PropertyId; public int QueryType; [MarshalAs(UnmanagedType.ByValArray,SizeConst=1)] public byte[] Extra; }
  [StructLayout(LayoutKind.Sequential)] struct SEEK { public uint Version; public uint Size; [MarshalAs(UnmanagedType.U1)] public bool IncursSeekPenalty; }
  [DllImport("kernel32.dll",CharSet=CharSet.Unicode,SetLastError=true)] static extern SafeFileHandle CreateFileW(string n,uint a,uint s,IntPtr sec,uint d,uint f,IntPtr t);
  [DllImport("kernel32.dll",SetLastError=true)] static extern bool DeviceIoControl(SafeFileHandle h,uint c,ref QUERY i,int il,out SEEK o,int ol,out int r,IntPtr ov);
  public static string Tipo(int n) {
    using (var h = CreateFileW(@"\\.\PhysicalDrive" + n, 0, 3, IntPtr.Zero, 3, 0, IntPtr.Zero)) {
      if (h.IsInvalid) return "erro ao abrir: " + Marshal.GetLastWin32Error();
      var q = new QUERY { PropertyId = 7, QueryType = 0, Extra = new byte[1] }; SEEK o; int r;
      if (!DeviceIoControl(h, 0x2D1400, ref q, Marshal.SizeOf(typeof(QUERY)), out o, Marshal.SizeOf(typeof(SEEK)), out r, IntPtr.Zero)) return "erro na consulta: " + Marshal.GetLastWin32Error();
      return o.IncursSeekPenalty ? "HD (tem penalidade de busca)" : "SSD (sem penalidade de busca)";
    }
  }
}
'@
    Get-CimInstance Win32_DiskDrive | ForEach-Object { "Disco $($_.Index): " + [Disco]::Tipo([int]$_.Index) }
    "Letras e particoes:"
    Get-CimInstance Win32_LogicalDiskToPartition | ForEach-Object { "$($_.Dependent.DeviceID) -> $($_.Antecedent.DeviceID)" }
    Get-CimInstance Win32_LogicalDisk -Filter 'DriveType=3' | Select-Object DeviceID, VolumeName, FileSystem, @{n = 'TotalGB'; e = { [math]::Round($_.Size / 1GB, 1) } }, @{n = 'LivreGB'; e = { [math]::Round($_.FreeSpace / 1GB, 1) } }, @{n = 'LivrePct'; e = { [math]::Round(100 * $_.FreeSpace / $_.Size, 1) } } | Format-Table -AutoSize | Out-String
}

Secao 'MONITOR (EDID no registro e modos do Windows)' {
    "Monitores presentes:"
    Get-CimInstance Win32_PnPEntity -Filter "PNPClass='Monitor'" | Select-Object Name, DeviceID, Status, Present | Format-Table -AutoSize | Out-String -Width 200
    $raiz = 'HKLM:\SYSTEM\CurrentControlSet\Enum\DISPLAY'
    Get-ChildItem $raiz -ErrorAction SilentlyContinue | ForEach-Object {
        $modelo = $_.PSChildName
        Get-ChildItem $_.PSPath -ErrorAction SilentlyContinue | ForEach-Object {
            $edid = (Get-ItemProperty (Join-Path $_.PSPath 'Device Parameters') -Name EDID -ErrorAction SilentlyContinue).EDID
            if ($edid -and $edid.Length -ge 128) {
                $nome = ''; $faixa = ''; $nativa = ''
                foreach ($o in 54, 72, 90, 108) {
                    if ($edid[$o] -ne 0 -or $edid[$o + 1] -ne 0) {
                        if (-not $nativa) {
                            $w = $edid[$o + 2] + (($edid[$o + 4] -band 0xF0) * 16)
                            $h = $edid[$o + 5] + (($edid[$o + 7] -band 0xF0) * 16)
                            $nativa = "${w}x${h}"
                        }
                    } elseif ($edid[$o + 3] -eq 0xFC) {
                        $nome = (-join ($edid[($o + 5)..($o + 17)] | ForEach-Object { [char]$_ })).Trim()
                    } elseif ($edid[$o + 3] -eq 0xFD) {
                        $faixa = "$($edid[$o + 5])-$($edid[$o + 6]) Hz"
                    }
                }
                $freesync = $false
                if ($edid.Length -ge 256 -and $edid[128] -eq 2) {
                    $i = 132; $fim = 128 + $edid[130]
                    while ($i -lt $fim) {
                        $tag = $edid[$i] -shr 5; $len = $edid[$i] -band 0x1F
                        if ($tag -eq 3 -and $len -ge 3 -and $edid[$i + 1] -eq 0x1A -and $edid[$i + 2] -eq 0 -and $edid[$i + 3] -eq 0) { $freesync = $true }
                        $i += $len + 1
                    }
                }
                "EDID $modelo\$($_.PSChildName): nome='$nome' nativa=$nativa faixa=$faixa FreeSync_no_EDID=$freesync"
            }
        }
    }
    Add-Type -TypeDefinition @'
using System; using System.Runtime.InteropServices;
public static class Tela {
  [StructLayout(LayoutKind.Sequential,CharSet=CharSet.Ansi)] public struct DEVMODE {
    [MarshalAs(UnmanagedType.ByValTStr,SizeConst=32)] public string dmDeviceName;
    public short dmSpecVersion, dmDriverVersion, dmSize, dmDriverExtra; public int dmFields;
    public int dmPositionX, dmPositionY, dmDisplayOrientation, dmDisplayFixedOutput;
    public short dmColor, dmDuplex, dmYResolution, dmTTOption, dmCollate;
    [MarshalAs(UnmanagedType.ByValTStr,SizeConst=32)] public string dmFormName;
    public short dmLogPixels; public int dmBitsPerPel, dmPelsWidth, dmPelsHeight, dmDisplayFlags, dmDisplayFrequency;
    public int dmICMMethod, dmICMIntent, dmMediaType, dmDitherType, dmReserved1, dmReserved2, dmPanningWidth, dmPanningHeight;
  }
  [DllImport("user32.dll",CharSet=CharSet.Ansi)] public static extern bool EnumDisplaySettingsA(string dev, int mode, ref DEVMODE dm);
}
'@
    $dm = New-Object Tela+DEVMODE
    $dm.dmSize = [System.Runtime.InteropServices.Marshal]::SizeOf([type]'Tela+DEVMODE')
    if ([Tela]::EnumDisplaySettingsA($null, -1, [ref]$dm)) { "Modo atual da tela principal: $($dm.dmPelsWidth)x$($dm.dmPelsHeight) @ $($dm.dmDisplayFrequency) Hz, $($dm.dmBitsPerPel) bits" }
    $modos = New-Object System.Collections.Generic.List[string]
    $i = 0
    while ([Tela]::EnumDisplaySettingsA($null, $i, [ref]$dm)) {
        if ($dm.dmBitsPerPel -eq 32) { $modos.Add(('{0:D5}x{1:D5} {2:D3}' -f $dm.dmPelsWidth, $dm.dmPelsHeight, $dm.dmDisplayFrequency)) }
        $i++
    }
    "Modos oferecidos (maiores primeiro; largura x altura e Hz):"
    $modos | Sort-Object -Unique -Descending | Select-Object -First 14
}

Secao 'PLANO DE ENERGIA' {
    "Ativo (GUID): " + (Valor 'HKLM:\SYSTEM\CurrentControlSet\Control\Power\User\PowerSchemes' 'ActivePowerScheme')
    powercfg /list
}

Secao 'MODO DE JOGO E GAME BAR (fora de pacote: este HKCU e o real)' {
    "AutoGameModeEnabled: " + (Valor 'HKCU:\Software\Microsoft\GameBar' 'AutoGameModeEnabled')
    "AllowAutoGameMode: " + (Valor 'HKCU:\Software\Microsoft\GameBar' 'AllowAutoGameMode')
    "AppCaptureEnabled: " + (Valor 'HKCU:\Software\Microsoft\Windows\CurrentVersion\GameDVR' 'AppCaptureEnabled')
    "HistoricalCaptureEnabled: " + (Valor 'HKCU:\Software\Microsoft\Windows\CurrentVersion\GameDVR' 'HistoricalCaptureEnabled')
    "GameDVR_Enabled: " + (Valor 'HKCU:\System\GameConfigStore' 'GameDVR_Enabled')
}

Secao 'INTEGRIDADE DE MEMORIA / VBS (registro e processos)' {
    "EnableVirtualizationBasedSecurity: " + (Valor 'HKLM:\SYSTEM\CurrentControlSet\Control\DeviceGuard' 'EnableVirtualizationBasedSecurity')
    "HVCI Enabled: " + (Valor 'HKLM:\SYSTEM\CurrentControlSet\Control\DeviceGuard\Scenarios\HypervisorEnforcedCodeIntegrity' 'Enabled')
    "Hipervisor ativo: $((Get-CimInstance Win32_ComputerSystem).HypervisorPresent)"
    "Processo 'Secure System' (existe quando o VBS roda): $([bool](Get-Process -Name 'Secure System' -ErrorAction SilentlyContinue))"
}

Secao 'REDE (.NET)' {
    [System.Net.NetworkInformation.NetworkInterface]::GetAllNetworkInterfaces() | Where-Object { $_.OperationalStatus -eq 'Up' -and $_.NetworkInterfaceType -ne 'Loopback' } | Select-Object Name, Description, NetworkInterfaceType, @{n = 'Mbps'; e = { [math]::Round($_.Speed / 1e6) } } | Format-Table -AutoSize | Out-String -Width 200
    netsh wlan show interfaces 2>$null | Select-String -Pattern 'SSID|Sinal|Signal|Canal|Channel' | ForEach-Object { $_.Line.Trim() }
}

Secao 'NOMES DOS CONTADORES' {
    $sets = Get-Counter -ListSet * -ErrorAction SilentlyContinue
    foreach ($n in 'Processor', 'Memory', 'PhysicalDisk', 'Paging File', 'System', 'Process') {
        $s = $sets | Where-Object { $_.CounterSetName -eq $n }
        if ($s) {
            "[$n]"
            $s.Paths | Where-Object { $_ -match '% Processor Time|% Privileged Time|% Interrupt Time|% DPC Time|Available MBytes|Pages/sec|% Committed Bytes|% Disk Time|% Idle Time|Current Disk Queue|% Usage$|Processes$|Threads$|Pool Nonpaged Bytes' }
        } else { "[$n] nao existe com esse nome" }
    }
    "Conjuntos ligados a disco, sistema e paginacao:"
    $sets | Where-Object { $_.CounterSetName -match 'Disk|Disco|System|Sistema|Paging|Pagina' } | Select-Object -ExpandProperty CounterSetName | Sort-Object
}

if ($script:erros -eq 0) { "`nFIM OK" } else { "`nFIM ERRO ($script:erros secoes com erro)" }
Stop-Transcript | Out-Null
