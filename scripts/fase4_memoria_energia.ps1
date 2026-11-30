# FASE 4 - Memoria, energia e manutencao do SSD. Precisa de administrador (exceto -DryRun).
# O que faz (cada item com backup antes e conferencia depois):
#   1. SysMain: Desativado -> Automatico e iniciado (a compressao de memoria depende dele).
#   2. Compressao de memoria ligada (Enable-MMAgent). Com 12 GB de RAM, guarda mais na RAM e pagina menos no SSD.
#   3. Despejo de memoria pequeno (minidump) ligado, para a proxima queda deixar um codigo.
#   4. Manutencao automatica religada (MaintenanceDisabled 1 -> 0), para o TRIM semanal voltar a rodar.
#   5. TRIM do C: agora, uma vez (defrag C: /L, que no SSD so faz retrim).
#   6. Plano de energia: Equilibrado com estado minimo do processador de volta ao padrao do Windows (5%) e ativado.
#      O "Desempenho Maximo" e o "Alto desempenho" continuam existindo para o teste A/B.
# Reverter: fase4_memoria_energia_reverter.ps1 (le o estado salvo em backups\fase4_energia\<data>).
param([switch]$DryRun)

$ErrorActionPreference = 'Stop'
$raiz = 'C:\OtimizacaoPC'
$ts = Get-Date -Format 'yyyyMMdd_HHmmss'
$modo = if ($DryRun) { 'DRYRUN' } else { 'APLICAR' }
Start-Transcript -Path "$raiz\logs\fase4_memoria_energia_${modo}_$ts.log" -Force | Out-Null
$bk = "$raiz\backups\fase4_energia\$ts"
$equilibrado = '381b4222-f694-41f0-9685-ff5bb260df2e'
$falhas = 0
$ok = $false

function Acao([string]$descricao, [scriptblock]$bloco) {
    if ($DryRun) { "[DRYRUN] $descricao"; return }
    try { & $bloco; "OK   $descricao" } catch { $script:falhas++; "FALHA $descricao -> $($_.Exception.Message)" }
}
function ValorReg([string]$chave, [string]$nome) {
    try { (Get-ItemProperty -LiteralPath $chave -Name $nome -ErrorAction Stop).$nome } catch { $null }
}
function IndiceProc([string]$esquema, [string]$ajuste) {
    $q = (& powercfg.exe /query $esquema SUB_PROCESSOR $ajuste) -join "`n"
    $ac = [regex]::Match($q, '(?:Correntes Alternadas Atuais|Current AC Power Setting Index):\s*0x([0-9a-fA-F]+)').Groups[1].Value
    $dc = [regex]::Match($q, '(?:Correntes Cont[ií]nuas Atuais|Current DC Power Setting Index):\s*0x([0-9a-fA-F]+)').Groups[1].Value
    [pscustomobject]@{ AC = $(if ($ac) { [Convert]::ToInt32($ac, 16) } else { $null }); DC = $(if ($dc) { [Convert]::ToInt32($dc, 16) } else { $null }) }
}

try {
    "Modo: $modo"
    $id = [Security.Principal.WindowsIdentity]::GetCurrent()
    $admin = (New-Object Security.Principal.WindowsPrincipal $id).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    "Usuario: $($id.Name) | Administrador: $admin"
    if (-not $DryRun -and -not $admin) { throw 'Precisa rodar como administrador.' }

    # ---------- estado antes ----------
    $svcChave = 'HKLM:\SYSTEM\CurrentControlSet\Services\SysMain'
    $crashChave = 'HKLM:\SYSTEM\CurrentControlSet\Control\CrashControl'
    $manutChave = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Schedule\Maintenance'
    $ativoAntes = [regex]::Match(((& powercfg.exe /getactivescheme) -join ' '), '[0-9a-fA-F]{8}-[0-9a-fA-F-]{27}').Value
    $mm = $null
    try { $mm = Get-MMAgent -ErrorAction Stop } catch { "Aviso: Get-MMAgent falhou ($($_.Exception.Message)). A classe PS_MMAgent precisa ser registrada (fase4_aplicar.ps1 faz isso)." }
    $antes = [ordered]@{
        Criado = (Get-Date).ToString('s')
        SysMainStart = ValorReg $svcChave 'Start'
        SysMainStatus = [string](Get-Service SysMain -ErrorAction SilentlyContinue).Status
        MemoryCompression = $(if ($mm) { [bool]$mm.MemoryCompression } else { $null })
        PageCombining = $(if ($mm) { [bool]$mm.PageCombining } else { $null })
        CrashDumpEnabled = ValorReg $crashChave 'CrashDumpEnabled'
        MaintenanceDisabled = ValorReg $manutChave 'MaintenanceDisabled'
        PlanoAtivo = $ativoAntes
        EquilibradoMinAC = (IndiceProc $equilibrado 'PROCTHROTTLEMIN').AC
        EquilibradoMinDC = (IndiceProc $equilibrado 'PROCTHROTTLEMIN').DC
    }
    '=== Estado antes ==='
    foreach ($k in $antes.Keys) { "{0,-22} {1}" -f $k, $antes[$k] }

    if (-not $DryRun) {
        New-Item -ItemType Directory -Force -Path $bk | Out-Null
        $antes | ConvertTo-Json | Out-File "$bk\estado_antes.json" -Encoding utf8
        foreach ($par in @(@('HKLM\SYSTEM\CurrentControlSet\Services\SysMain', 'SysMain.reg'), @('HKLM\SYSTEM\CurrentControlSet\Control\CrashControl', 'CrashControl.reg'), @('HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Schedule\Maintenance', 'Maintenance.reg'))) {
            & reg.exe export $par[0] "$bk\$($par[1])" /y | Out-Null
            if ($LASTEXITCODE -ne 0) { throw "reg export falhou: $($par[0]). Nada foi alterado." }
        }
        & powercfg.exe /export "$bk\plano_ativo_antes.pow" $ativoAntes | Out-Null
        & powercfg.exe /export "$bk\equilibrado_antes.pow" $equilibrado | Out-Null
        Set-Content -LiteralPath "$raiz\backups\fase4_energia\ultimo.txt" -Value $bk -Encoding UTF8
        "Backup em $bk"
    }

    '=== Mudancas ==='
    # 1. SysMain
    if ($antes.SysMainStart -ne 2) {
        Acao "SysMain: inicio $($antes.SysMainStart) -> 2 (Automatico)" { & sc.exe config SysMain start= auto | Out-Null; if ($LASTEXITCODE -ne 0) { throw "sc config retornou $LASTEXITCODE" } }
    } else { 'SysMain ja esta Automatico.' }
    if ($antes.SysMainStatus -ne 'Running') { Acao 'SysMain: iniciar agora' { Start-Service SysMain -ErrorAction Stop } }

    # 2. Compressao de memoria
    if ($antes.MemoryCompression -eq $true) { 'Compressao de memoria ja esta ligada.' }
    else { Acao 'Compressao de memoria: ligar (Enable-MMAgent -MemoryCompression)' { Enable-MMAgent -MemoryCompression -ErrorAction Stop } }

    # 3. Minidump
    if ($antes.CrashDumpEnabled -ne 3) {
        Acao "Despejo de memoria: CrashDumpEnabled $($antes.CrashDumpEnabled) -> 3 (pequeno, em C:\Windows\Minidump)" { Set-ItemProperty -LiteralPath $crashChave -Name CrashDumpEnabled -Value 3 -Type DWord }
    } else { 'Despejo pequeno ja esta ligado.' }

    # 4. Manutencao automatica
    if ($antes.MaintenanceDisabled -eq 1) {
        Acao 'Manutencao automatica: MaintenanceDisabled 1 -> 0' { Set-ItemProperty -LiteralPath $manutChave -Name MaintenanceDisabled -Value 0 -Type DWord }
    } else { 'Manutencao automatica ja esta ligada.' }

    # 5. TRIM agora
    Acao 'TRIM do C: agora (defrag C: /L)' { $o = & defrag.exe C: /L /U /V 2>&1; $o | ForEach-Object { "   $_" }; if ($LASTEXITCODE -ne 0) { throw "defrag retornou $LASTEXITCODE" } }

    # 6. Plano de energia
    if ($antes.EquilibradoMinAC -ne 5 -or $antes.EquilibradoMinDC -ne 5) {
        Acao "Equilibrado: estado minimo do processador $($antes.EquilibradoMinAC)%/$($antes.EquilibradoMinDC)% -> 5%/5%" {
            & powercfg.exe /setacvalueindex $equilibrado SUB_PROCESSOR PROCTHROTTLEMIN 5; if ($LASTEXITCODE -ne 0) { throw 'setacvalueindex falhou' }
            & powercfg.exe /setdcvalueindex $equilibrado SUB_PROCESSOR PROCTHROTTLEMIN 5; if ($LASTEXITCODE -ne 0) { throw 'setdcvalueindex falhou' }
        }
    } else { 'Equilibrado ja esta com minimo de 5%.' }
    if ($ativoAntes -ne $equilibrado) { Acao 'Ativar o plano Equilibrado' { & powercfg.exe /setactive $equilibrado; if ($LASTEXITCODE -ne 0) { throw 'setactive falhou' } } }
    else { 'Equilibrado ja e o plano ativo.' }

    # ---------- conferencia ----------
    if (-not $DryRun) {
        '=== Conferencia ==='
        $mm2 = $null; try { $mm2 = Get-MMAgent -ErrorAction Stop } catch { }
        "SysMain: inicio $(ValorReg $svcChave 'Start') | estado $((Get-Service SysMain).Status)"
        "Compressao de memoria: $(if ($mm2) { $mm2.MemoryCompression } else { 'nao foi possivel ler' })"
        "CrashDumpEnabled: $(ValorReg $crashChave 'CrashDumpEnabled') | MaintenanceDisabled: $(ValorReg $manutChave 'MaintenanceDisabled')"
        $p = IndiceProc $equilibrado 'PROCTHROTTLEMIN'
        "Equilibrado minimo: $($p.AC)% / $($p.DC)% | plano ativo: $((& powercfg.exe /getactivescheme) -join ' ')"
        "Para desfazer: $raiz\scripts\fase4_memoria_energia_reverter.ps1"
        'A compressao de memoria vale a partir do proximo reinicio.'
    }
    if ($falhas -gt 0) { throw "$falhas item(ns) falharam." }
    $ok = $true
} catch {
    "ERRO: $($_.Exception.Message)"
} finally {
    if ($ok) { 'FIM OK' } else { 'FIM ERRO' }
    Stop-Transcript | Out-Null
}
