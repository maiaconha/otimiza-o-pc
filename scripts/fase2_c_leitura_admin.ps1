# FASE 2 (c) Disco - leituras que so funcionam como ADMINISTRADOR.
# SOMENTE LEITURA: nao apaga, nao move, nao limpa e nao muda configuracao nenhuma.
# Como rodar (a pessoa executa e clica "Sim" no UAC):
#   Start-Process powershell.exe -Verb RunAs -ArgumentList '-NoProfile -ExecutionPolicy Bypass -File "C:\OtimizacaoPC\scripts\fase2_c_leitura_admin.ps1"'
# Duracao estimada: 3 a 8 minutos (o DISM /AnalyzeComponentStore e o mais demorado).
param([int]$SegundosAmostra = 60)

$ErrorActionPreference = 'Continue'
$ts = Get-Date -Format 'yyyyMMdd_HHmmss'
$logDir = 'C:\OtimizacaoPC\logs'
if (-not (Test-Path $logDir)) { New-Item -ItemType Directory -Path $logDir | Out-Null }
Start-Transcript -Path (Join-Path $logDir "fase2_c_leitura_admin_$ts.log") | Out-Null
$ok = $true

function Titulo([string]$t) { ''; '=' * 70; $t; '=' * 70 }

function Medir([string]$p) {
    # Soma tamanhos com enumeracao .NET; nao abre arquivos.
    $r = [ordered]@{ Caminho = $p; Existe = $false; MB = 0; Arquivos = 0; Negados = 0 }
    if (-not [IO.Directory]::Exists($p)) { if ([IO.File]::Exists($p)) { $r.Existe = $true; $r.MB = [math]::Round((New-Object IO.FileInfo($p)).Length / 1MB, 1); $r.Arquivos = 1 }; return [pscustomobject]$r }
    $r.Existe = $true; $tot = 0L; $n = 0; $neg = 0
    $pilha = New-Object System.Collections.Stack; $pilha.Push($p)
    while ($pilha.Count -gt 0) {
        $d = $pilha.Pop()
        try { $itens = (New-Object IO.DirectoryInfo($d)).GetFileSystemInfos() } catch { $neg++; continue }
        foreach ($i in $itens) {
            if (($i.Attributes -band [IO.FileAttributes]::Directory) -ne 0) {
                if (($i.Attributes -band [IO.FileAttributes]::ReparsePoint) -eq 0) { $pilha.Push($i.FullName) }
            } else { $tot += $i.Length; $n++ }
        }
    }
    $r.MB = [math]::Round($tot / 1MB, 1); $r.Arquivos = $n; $r.Negados = $neg
    [pscustomobject]$r
}

try {
    $adm = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    "Administrador: $adm"
    if (-not $adm) { throw 'Este script precisa ser aberto como administrador (veja o comando no topo do arquivo).' }

    Titulo '1) Copias de sombra e pontos de restauracao (vssadmin, so leitura)'
    vssadmin list shadowstorage 2>&1 | Out-String
    $sombras = vssadmin list shadows 2>&1 | Out-String
    'Copias de sombra existentes: ' + ([regex]::Matches($sombras, 'ID da c[oó]pia de sombra|Shadow Copy ID')).Count
    try { Get-ComputerRestorePoint -ErrorAction Stop | Select-Object SequenceNumber, CreationTime, Description | Format-Table -AutoSize | Out-String } catch { "Get-ComputerRestorePoint falhou: $($_.Exception.Message)" }

    Titulo '2) Compressao de memoria e paginacao (Get-MMAgent, so leitura)'
    try { Get-MMAgent -ErrorAction Stop | Format-List | Out-String } catch { "Get-MMAgent falhou (WMI danificado?): $($_.Exception.Message)" }
    Get-Process -Name 'Memory Compression' -ErrorAction SilentlyContinue | Select-Object Name, Id, @{n='WS_MB';e={[math]::Round($_.WorkingSet64/1MB)}} | Format-Table | Out-String
    Get-CimInstance Win32_PageFileUsage | Select-Object Name, AllocatedBaseSize, CurrentUsage, PeakUsage | Format-Table -AutoSize | Out-String
    Get-CimInstance Win32_PageFileSetting | Select-Object Name, InitialSize, MaximumSize | Format-Table -AutoSize | Out-String

    Titulo '3) TRIM do SSD e otimizacao agendada (so leitura)'
    fsutil behavior query DisableDeleteNotify 2>&1 | Out-String
    schtasks /query /tn '\Microsoft\Windows\Defrag\ScheduledDefrag' /fo LIST /v 2>&1 | Select-String -Pattern 'Status|Estado|Pr.xima|Next Run|.ltima|Last Run|Resultado|Result' | Out-String

    Titulo '4) Tamanho de pastas protegidas (so leitura)'
    $sidAtual = [Security.Principal.WindowsIdentity]::GetCurrent().User.Value
    $alvos = @(
        "$env:windir\Temp",
        "$env:windir\LiveKernelReports",
        "$env:windir\Prefetch",
        "$env:windir\Logs\CBS",
        "$env:windir\SoftwareDistribution",
        "$env:windir\ServiceProfiles\NetworkService\AppData\Local\Microsoft\Windows\DeliveryOptimization",
        "$env:ProgramData\Microsoft\Windows\WER",
        "$env:ProgramData\Microsoft\Windows Defender",
        "$env:ProgramData\Microsoft\Search\Data",
        'C:\$Recycle.Bin',
        "C:\`$Recycle.Bin\$sidAtual",
        'C:\System Volume Information',
        'C:\Program Files\Roblox\Versions',
        'C:\Windows\WinSxS'
    )
    $alvos | ForEach-Object { Medir $_ } | Format-Table -AutoSize | Out-String -Width 220
    '(WinSxS: o tamanho acima conta "hard links" em dobro; o numero real vem do DISM no item 5.)'
    'Pastas na Lixeira de C: por usuario (SID):'
    Get-ChildItem 'C:\$Recycle.Bin' -Force -ErrorAction SilentlyContinue | ForEach-Object { $m = Medir $_.FullName; [pscustomobject]@{ SID = $_.Name; MB = $m.MB; Arquivos = $m.Arquivos } } | Format-Table -AutoSize | Out-String

    Titulo '5) Repositorio de componentes (DISM /AnalyzeComponentStore, so analise)'
    'Isto so ANALISA. Nao rode /StartComponentCleanup sem aprovacao.'
    dism.exe /Online /Cleanup-Image /AnalyzeComponentStore 2>&1 | Out-String

    Titulo "6) Quem grava em disco por processo (contador por processo, 2 leituras com $SegundosAmostra s de intervalo)"
    'Este contador conta SO bytes do sistema de arquivos (disco), diferente do IO Write Bytes/sec, que inclui rede.'
    $pares = @(
        @{ Rotulo = 'GRAVADOS'; Nomes = @('\FileSystem Disk Activity(*)\FileSystem Bytes Written', '\Atividade de Disco FileSystem(*)\Bytes Gravados pelo FileSystem') },
        @{ Rotulo = 'LIDOS'; Nomes = @('\FileSystem Disk Activity(*)\FileSystem Bytes Read', '\Atividade de Disco FileSystem(*)\Bytes Lidos pelo FileSystem') }
    )
    $achou = @{}
    foreach ($par in $pares) {
        foreach ($n in $par.Nomes) { try { $t = Get-Counter $n -ErrorAction Stop; if ($t.CounterSamples.Count -gt 2) { $achou[$par.Rotulo] = $n; break } } catch { } }
    }
    if ($achou.Count -gt 0) {
        $a = @{}
        foreach ($r in $achou.Keys) { $a[$r] = @{}; (Get-Counter $achou[$r]).CounterSamples | ForEach-Object { $a[$r][$_.InstanceName] = $_.CookedValue } }
        Start-Sleep -Seconds $SegundosAmostra
        foreach ($r in $achou.Keys) {
            $b = (Get-Counter $achou[$r]).CounterSamples
            "Bytes $r acumulados (desde o inicio de cada processo), top 20, em MB:"
            $b | Sort-Object CookedValue -Descending | Select-Object -First 20 InstanceName, @{n='MB';e={[math]::Round($_.CookedValue/1MB,1)}} | Format-Table -AutoSize | Out-String
            "Bytes $r nos ultimos $SegundosAmostra s, top 20, em MB:"
            $b | ForEach-Object { $antes = 0; if ($a[$r].ContainsKey($_.InstanceName)) { $antes = $a[$r][$_.InstanceName] }; [pscustomobject]@{ Processo = $_.InstanceName; MB = [math]::Round(($_.CookedValue - $antes)/1MB, 2) } } | Sort-Object MB -Descending | Select-Object -First 20 | Format-Table -AutoSize | Out-String
        }
    } else {
        'Contador por processo indisponivel neste PC. Alternativa manual: Monitor de Recursos (resmon) > Disco > "Processos com Atividade de Disco", ordenar por "Gravacao (B/s)".'
    }
    'Paginacao e disco no mesmo periodo (media de 10 leituras a cada 2 s):'
    $c = Get-Counter -Counter '\Memory\Page Writes/sec','\Memory\Pages Output/sec','\Memory\Pages Input/sec','\PhysicalDisk(*)\Disk Write Bytes/sec','\PhysicalDisk(*)\Disk Read Bytes/sec' -SampleInterval 2 -MaxSamples 10 -ErrorAction SilentlyContinue
    $c | ForEach-Object { $_.CounterSamples } | Group-Object Path | ForEach-Object { [pscustomobject]@{ Contador = ($_.Name -replace '^\\\\[^\\]+',''); Media = [math]::Round(($_.Group | Measure-Object CookedValue -Average).Average, 1) } } | Format-Table -AutoSize | Out-String -Width 200

    Titulo '7) Espaco livre no fim'
    Get-CimInstance Win32_LogicalDisk | Select-Object DeviceID, @{n='LivreGB';e={[math]::Round($_.FreeSpace/1GB,2)}}, @{n='TotalGB';e={[math]::Round($_.Size/1GB,2)}} | Format-Table | Out-String
} catch {
    $ok = $false
    "ERRO: $($_.Exception.Message)"
}
if ($ok) { 'FIM OK' } else { 'FIM ERRO' }
Stop-Transcript | Out-Null
