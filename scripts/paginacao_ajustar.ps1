# Ajusta o tamanho do arquivo de paginacao (C:\pagefile.sys). NAO desliga a paginacao (regra 8).
# Medido em 2026-11-12: RAM 11,9 GB; pagefile fixo 18432/36864 MB; uso do pagefile 0,9-1,5 GB; commit 20,3 GB no pico (compilando).
# Novo padrao: inicial 8192 MB, maximo 24576 MB -> limite de commit 20 GB de cara, crescendo ate 36 GB se precisar.
# Libera ~10 GB no SSD DEPOIS DE REINICIAR. Precisa de administrador.
# Uso: paginacao_ajustar.ps1 [-DryRun] [-InicialMB 8192] [-MaximoMB 24576]
# Reversao: paginacao_reverter.ps1
param([switch]$DryRun, [int]$InicialMB = 8192, [int]$MaximoMB = 24576)
$raiz = 'C:\OtimizacaoPC'
$ts = Get-Date -Format 'yyyyMMdd_HHmmss'
Start-Transcript -Path "$raiz\logs\paginacao_ajustar_$ts.log" -Force | Out-Null
$ok = $false
try {
    $adm = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    if (-not $adm) { throw 'precisa ser executado como administrador' }
    if ($InicialMB -lt 4096 -or $MaximoMB -lt $InicialMB) { throw "valores invalidos: inicial $InicialMB, maximo $MaximoMB" }
    $k = 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management'
    $atual = (Get-ItemProperty $k).PagingFiles
    "Modo: " + $(if ($DryRun) { 'SIMULACAO' } else { 'APLICAR' })
    "Atual: $($atual -join ' | ')"
    $novo = "c:\pagefile.sys $InicialMB $MaximoMB"
    "Novo:  $novo"
    $c = (Get-Counter '\Memory\Committed Bytes', '\Memory\Commit Limit').CounterSamples
    "Commit agora: {0:N1} GB de {1:N1} GB" -f ($c[0].CookedValue / 1GB), ($c[1].CookedValue / 1GB)
    if ($c[0].CookedValue / 1MB -gt ((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory / 1MB + $InicialMB)) { "AVISO: o commit de agora passa de RAM + $InicialMB MB; o Windows vai crescer o pagefile nesses momentos (ate $MaximoMB MB)." }
    if (-not $DryRun) {
        $bk = "$raiz\backups\paginacao\$ts"; New-Item -ItemType Directory -Force $bk | Out-Null
        $ErrorActionPreference = 'Continue'
        & reg.exe export 'HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management' "$bk\MemoryManagement.reg" /y 2>$null | Out-Null
        if ($LASTEXITCODE -ne 0) { throw "reg export falhou ($LASTEXITCODE)" }
        $ErrorActionPreference = 'Stop'
        "Backup: $bk\MemoryManagement.reg"
        try { Checkpoint-Computer -Description "OtimizacaoPC paginacao $ts" -RestorePointType MODIFY_SETTINGS -ErrorAction Stop; "Ponto de restauracao criado." }
        catch { "AVISO: ponto de restauracao nao criado: $($_.Exception.Message)" }
        Set-ItemProperty -Path $k -Name PagingFiles -Value ([string[]]@($novo)) -Type MultiString
        "Gravado: " + ((Get-ItemProperty $k).PagingFiles -join ' | ')
        "REINICIE o PC para valer. Depois do reinicio o C:\pagefile.sys cai de 18 GB para ~$([math]::Round($InicialMB / 1024)) GB."
    }
    $ok = $true
} catch { "ERRO: $($_.Exception.Message)" }
if ($ok) { "`nFIM OK" } else { "`nFIM ERRO" }
Stop-Transcript | Out-Null
