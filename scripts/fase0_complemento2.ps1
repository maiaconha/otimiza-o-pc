# FASE 0 - complemento 2. SOMENTE LEITURA. Atualizacoes, licenca, erros de disco e sistema, monitor e Integridade de memoria.
$ts = Get-Date -Format 'yyyyMMdd_HHmmss'
Start-Transcript -Path "C:\OtimizacaoPC\logs\fase0_complemento2_$ts.log" -Force | Out-Null
$script:erros = 0

function Secao([string]$Titulo, [scriptblock]$Bloco) {
    "`n=== $Titulo ==="
    try { & $Bloco } catch { $script:erros++; "ERRO em ${Titulo}: $($_.Exception.Message)" }
}

Secao 'WINDOWS UPDATE: HISTORICO COMPLETO' {
    $q = (New-Object -ComObject Microsoft.Update.Session).CreateUpdateSearcher()
    $n = $q.GetTotalHistoryCount()
    $hist = @($q.QueryHistory(0, $n))
    $defender = @($hist | Where-Object { $_.Title -match 'KB2267602' })
    $loja = @($hist | Where-Object { $_.Title -match '^[0-9A-Z]{12}-' })
    $outros = @($hist | Where-Object { $_.Title -notmatch 'KB2267602' -and $_.Title -notmatch '^[0-9A-Z]{12}-' })
    "Total: $($hist.Count) | Assinaturas do Defender: $($defender.Count) | Apps da Loja: $($loja.Count) | Outros: $($outros.Count)"
    "Primeira entrada: $($hist[-1].Date) | Ultima entrada: $($hist[0].Date)"
    "Outros (ResultCode: 2=sucesso, 3=com erros, 4=falha, 5=abortado):"
    $outros | Select-Object -First 40 @{n = 'Data'; e = { $_.Date.ToString('yyyy-MM-dd') } }, @{n = 'Res'; e = { $_.ResultCode } }, @{n = 'Titulo'; e = { $_.Title } } | Format-Table -AutoSize | Out-String -Width 200
}

Secao 'WINDOWS UPDATE: SERVICOS E POLITICAS' {
    Get-Service wuauserv, UsoSvc, BITS, WaaSMedicSvc, DoSvc -ErrorAction SilentlyContinue | Select-Object Name, Status, StartType | Format-Table -AutoSize | Out-String
    foreach ($c in 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate', 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU', 'HKLM:\SOFTWARE\Microsoft\WindowsUpdate\UX\Settings') {
        if (Test-Path $c) {
            "[$c]"
            (Get-ItemProperty $c | Select-Object * -ExcludeProperty PS* | Format-List | Out-String).Trim()
        } else { "[$c] nao existe" }
    }
}

Secao 'IDENTIDADE DA INSTALACAO' {
    $oem = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\OEMInformation'
    if (Test-Path $oem) { (Get-ItemProperty $oem | Select-Object * -ExcludeProperty PS* | Format-List | Out-String).Trim() } else { "OEMInformation nao existe" }
    "Validade da licenca (slmgr /xpr):"
    cscript //nologo C:\Windows\System32\slmgr.vbs /xpr 2>&1 | ForEach-Object { "$_" }
}

Secao 'HIPERVISOR E VIRTUALIZACAO (so leitura)' {
    Get-Service vmms, vmcompute, HvHost, WSLService, LxssManager, 'com.docker.service' -ErrorAction SilentlyContinue | Select-Object Name, Status, StartType | Format-Table -AutoSize | Out-String
}

Secao 'INTEGRIDADE DE MEMORIA (consulta do kernel, so leitura)' {
    Add-Type -TypeDefinition @'
using System; using System.Runtime.InteropServices;
public static class CI {
  [StructLayout(LayoutKind.Sequential)] public struct SCI { public uint Length; public uint Options; }
  [DllImport("ntdll.dll")] public static extern int NtQuerySystemInformation(int c, ref SCI i, int l, out int r);
  public static uint Ler() { var s = new SCI { Length = 8 }; int r; int st = NtQuerySystemInformation(103, ref s, 8, out r); if (st != 0) throw new Exception("status " + st); return s.Options; }
}
'@
    $o = [CI]::Ler()
    "Opcoes de integridade de codigo: 0x{0:X}" -f $o
    "Integridade de memoria (HVCI) ativa: $(($o -band 0x400) -ne 0)"
    "Modo de teste de assinatura ativo: $(($o -band 0x02) -ne 0)"
}

Secao 'MODOS DE TELA' {
    Add-Type -TypeDefinition @'
using System; using System.Runtime.InteropServices;
public static class Tela2 {
  [StructLayout(LayoutKind.Sequential,CharSet=CharSet.Ansi)] public struct DEVMODE {
    [MarshalAs(UnmanagedType.ByValTStr,SizeConst=32)] public string dmDeviceName;
    public short dmSpecVersion, dmDriverVersion, dmSize, dmDriverExtra; public int dmFields;
    public int dmPositionX, dmPositionY, dmDisplayOrientation, dmDisplayFixedOutput;
    public short dmColor, dmDuplex, dmYResolution, dmTTOption, dmCollate;
    [MarshalAs(UnmanagedType.ByValTStr,SizeConst=32)] public string dmFormName;
    public short dmLogPixels; public int dmBitsPerPel, dmPelsWidth, dmPelsHeight, dmDisplayFlags, dmDisplayFrequency;
    public int dmICMMethod, dmICMIntent, dmMediaType, dmDitherType, dmReserved1, dmReserved2, dmPanningWidth, dmPanningHeight;
  }
  [DllImport("user32.dll",CharSet=CharSet.Ansi)] static extern bool EnumDisplaySettingsA(string dev, int mode, ref DEVMODE dm);
  public static string[] Modos() {
    var lista = new System.Collections.Generic.List<string>();
    var dm = new DEVMODE(); dm.dmSize = (short)Marshal.SizeOf(typeof(DEVMODE));
    if (EnumDisplaySettingsA(null, -1, ref dm)) lista.Add("ATUAL " + dm.dmPelsWidth + "x" + dm.dmPelsHeight + " @ " + dm.dmDisplayFrequency + " Hz");
    for (int i = 0; EnumDisplaySettingsA(null, i, ref dm); i++) if (dm.dmBitsPerPel == 32) lista.Add(string.Format("{0}x{1} @ {2} Hz", dm.dmPelsWidth, dm.dmPelsHeight, dm.dmDisplayFrequency));
    return lista.ToArray();
  }
}
'@
    $modos = [Tela2]::Modos()
    $modos | Where-Object { $_ -like 'ATUAL*' }
    "Modos com a maior resolucao e taxa:"
    $modos | Where-Object { $_ -notlike 'ATUAL*' } | Sort-Object -Unique | Sort-Object { [int]($_ -split 'x')[0] }, { [int](($_ -split '@ ')[1] -replace ' Hz', '') } -Descending | Select-Object -First 12
}

Secao 'ERROS NO LOG DO SISTEMA (ultimos 30 dias)' {
    $ev = @(Get-WinEvent -FilterHashtable @{ LogName = 'System'; Level = 1, 2, 3; StartTime = (Get-Date).AddDays(-30) } -ErrorAction SilentlyContinue)
    "Total de eventos criticos, de erro e de aviso: $($ev.Count)"
    $ev | Group-Object ProviderName, Id | Sort-Object Count -Descending | Select-Object -First 22 | ForEach-Object {
        $e = $_.Group[0]
        $m = ($e.Message -replace '\s+', ' ')
        "{0,5}x | {1} | ultimo {2:yyyy-MM-dd HH:mm} | {3}" -f $_.Count, $_.Name, $e.TimeCreated, $m.Substring(0, [math]::Min(120, $m.Length))
    }
    "Eventos que indicam disco ou instabilidade:"
    $ev | Where-Object { ($_.ProviderName -match 'disk|Ntfs|storahci|stornvme|StorPort|volmgr') -or ($_.ProviderName -match 'WHEA') -or ($_.ProviderName -match 'Kernel-Power' -and $_.Id -eq 41) -or ($_.ProviderName -match 'BugCheck') -or ($_.ProviderName -eq 'Display' -and $_.Id -eq 4101) } |
        Group-Object ProviderName, Id | Sort-Object Count -Descending | ForEach-Object {
            $e = $_.Group[0]
            $m = ($e.Message -replace '\s+', ' ')
            "{0,5}x | {1} | ultimo {2:yyyy-MM-dd HH:mm} | {3}" -f $_.Count, $_.Name, $e.TimeCreated, $m.Substring(0, [math]::Min(140, $m.Length))
        }
}

if ($script:erros -eq 0) { "`nFIM OK" } else { "`nFIM ERRO ($script:erros secoes com erro)" }
Stop-Transcript | Out-Null
