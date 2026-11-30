# FASE 2 (b) - reverter o que o fase2_b_aplicar.ps1 mudou
# Uso (elevado):  powershell.exe -NoProfile -ExecutionPolicy Bypass -File C:\OtimizacaoPC\scripts\fase2_b_reverter.ps1 -DryRun
#                 powershell.exe -NoProfile -ExecutionPolicy Bypass -File C:\OtimizacaoPC\scripts\fase2_b_reverter.ps1 [-PastaBackup C:\OtimizacaoPC\backups\b\AAAAMMDD_HHMMSS]
# O que volta sozinho: tipo de inicio dos servicos (Ds3Service, HidCerberus.Srv, SunshineService), tarefa \ScpUpdater
# e o HidGuardian (pelos passos do instalador oficial do BetterJoy).
# Programas desinstalados (ScpToolkit, Parsec) so voltam com o instalador oficial: o script mostra como.
param(
    [switch]$DryRun,
    [string]$PastaBackup
)

$ErrorActionPreference = 'Continue'
$ts     = Get-Date -Format 'yyyyMMdd_HHmmss'
$raiz   = 'C:\OtimizacaoPC'
$logDir = Join-Path $raiz 'logs'
$modo   = if ($DryRun) { 'DRYRUN' } else { 'REVERTER' }
New-Item -ItemType Directory -Force -Path $logDir | Out-Null
Start-Transcript -Path (Join-Path $logDir ("fase2_b_reverter_{0}_{1}.log" -f $modo, $ts)) | Out-Null

$script:erros = 0
function Passo([string]$msg) { Write-Host ''; Write-Host ("=== {0} ===" -f $msg) }
function Falha([string]$msg) { $script:erros++; Write-Host ("ERRO: {0}" -f $msg) }

function Inicio-Texto($start, $delayed) {
    switch ([int]$start) {
        0 { 'boot' }
        1 { 'system' }
        2 { if ([int]$delayed -eq 1) { 'delayed-auto' } else { 'auto' } }
        3 { 'demand' }
        4 { 'disabled' }
        default { $null }
    }
}

function Restaurar-Inicio($info) {
    if (-not $info) { return }
    $nome = [string]$info.Nome
    if (-not (Test-Path -LiteralPath ("HKLM:\SYSTEM\CurrentControlSet\Services\" + $nome))) { Write-Host ("Servico {0} nao existe mais (programa desinstalado). Nada a restaurar." -f $nome); return }
    $txt = Inicio-Texto $info.Start $info.DelayedAutostart
    if (-not $txt) { Falha ("Inicio original desconhecido para {0}" -f $nome); return }
    if ($DryRun) { Write-Host ("[DRYRUN] sc.exe config {0} start= {1}" -f $nome, $txt); return }
    $out = & sc.exe config $nome start= $txt 2>&1
    if ($LASTEXITCODE -ne 0) { Falha ("sc config {0} -> {1}: {2}" -f $nome, $LASTEXITCODE, ($out -join ' ')) }
    else { Write-Host ("OK: {0} voltou para '{1}'" -f $nome, $txt) }
}

try {
    $admin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    Write-Host ("Administrador: {0}" -f $admin)
    if (-not $DryRun -and -not $admin) { throw "Rode elevado (botao Sim no UAC)." }

    if (-not $PastaBackup) {
        $cands = Get-ChildItem -LiteralPath (Join-Path $raiz 'backups\b') -Directory -ErrorAction Stop | Sort-Object Name -Descending
        foreach ($c in $cands) { if (Test-Path -LiteralPath (Join-Path $c.FullName 'estado.json')) { $PastaBackup = $c.FullName; break } }
    }
    if (-not $PastaBackup -or -not (Test-Path -LiteralPath (Join-Path $PastaBackup 'estado.json'))) { throw "Nenhum backup com estado.json encontrado em backups\b." }
    Write-Host ("Usando backup: {0}" -f $PastaBackup)
    $estado = Get-Content -LiteralPath (Join-Path $PastaBackup 'estado.json') -Raw -ErrorAction Stop | ConvertFrom-Json
    if ($estado.DryRun) { throw "Esse estado.json veio de um DryRun; nada foi mudado." }
    $itens = $estado.Itens

    if ($itens.SunshineManual) {
        Passo 'Sunshine'
        Restaurar-Inicio $itens.SunshineManual.Servico
    }

    if ($itens.HidCerberus) {
        Passo 'HidCerberus.Srv'
        Restaurar-Inicio $itens.HidCerberus.Servico
        if (-not $DryRun -and (Test-Path -LiteralPath 'HKLM:\SYSTEM\CurrentControlSet\Services\HidCerberus.Srv')) {
            $null = & sc.exe start 'HidCerberus.Srv' 2>&1
            Write-Host ("sc start HidCerberus.Srv -> {0} (0 = ok, 1056 = ja rodando)" -f $LASTEXITCODE)
        }
    }

    if ($itens.HidGuardianCompleto) {
        Passo 'HidGuardian (passos do instalador oficial do BetterJoy)'
        Write-Host 'Atencao: isto devolve o filtro abandonado na classe HID e o servico sem assinatura no D:.'
        $dir    = 'D:\BetterJoy\Drivers\HIDGuardian\_drivers'
        $devcon = Join-Path $dir 'devcon.exe'
        $inf    = Join-Path $dir 'HidGuardian\HidGuardian.inf'
        $cerb   = Join-Path $dir 'HidCerberus.Srv\HidCerberus.Srv.exe'
        if (-not (Test-Path -LiteralPath $devcon) -or -not (Test-Path -LiteralPath $inf) -or -not (Test-Path -LiteralPath $cerb)) {
            Falha ("Arquivos do instalador oficial nao encontrados em {0}." -f $dir)
        } elseif ($DryRun) {
            Write-Host ("[DRYRUN] {0} install {1} Root\HidGuardian" -f $devcon, $inf)
            Write-Host ("[DRYRUN] {0} classfilter HIDClass upper -HidGuardian" -f $devcon)
            Write-Host ("[DRYRUN] {0} install ; net start ""HidCerberus Service""" -f $cerb)
        } else {
            Push-Location $dir
            try {
                $o = & $devcon install $inf 'Root\HidGuardian' 2>&1; Write-Host ($o -join "`n")
                $o = & $devcon classfilter HIDClass upper '-HidGuardian' 2>&1; Write-Host ($o -join "`n")
            } finally { Pop-Location }
            Push-Location (Split-Path $cerb)
            try { $o = & $cerb install 2>&1; Write-Host ($o -join "`n") } finally { Pop-Location }
            $null = & net.exe start 'HidCerberus Service' 2>&1
            $uf = (Get-ItemProperty -LiteralPath 'Registry::HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\Class\{745a17a0-74d3-11d0-b6fe-00a0c90f57da}').UpperFilters
            Write-Host ("UpperFilters da classe HID agora: {0}" -f ($uf -join ','))
            Write-Host ("Antes da mudanca era: {0}" -f (@($itens.HidGuardianCompleto.UpperFiltersAntes) -join ','))
            Write-Host 'Reinicie o PC.'
        }
    }

    if ($itens.ScpToolkit) {
        Passo 'ScpToolkit'
        $guid = '{1EA84ED4-28D4-4836-BF8B-0E31BF1704C5}'
        if (Test-Path -LiteralPath ("HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\" + $guid)) {
            Write-Host 'ScpToolkit continua instalado: restaurando o inicio do Ds3Service.'
            Restaurar-Inicio $itens.ScpToolkit.Ds3Service
        } else {
            Write-Host 'ScpToolkit foi desinstalado. Para ter de volta, use o instalador oficial do projeto (nao recomendado: abandonado desde 2016 e o driver ScpVBus nunca instalou neste PC).'
        }
        if ($itens.ScpToolkit.TarefaDesativadaPeloScript) {
            if ($DryRun) { Write-Host '[DRYRUN] schtasks /change /tn \ScpUpdater /enable' }
            else {
                $out = & schtasks.exe /change /tn '\ScpUpdater' /enable 2>&1
                if ($LASTEXITCODE -eq 0) { Write-Host 'OK: tarefa \ScpUpdater reativada.' } else { Write-Host ("Tarefa \ScpUpdater nao reativada: {0}" -f ($out -join ' ')) }
            }
        }
        $lnkBk = Join-Path $PastaBackup 'ScpToolkit Tray Notifications.lnk'
        if (Test-Path -LiteralPath $lnkBk) { Write-Host ("Copia do atalho de inicializacao guardada em: {0}" -f $lnkBk) }
    }

    if ($itens.Parsec) {
        Passo 'Parsec'
        Write-Host 'Programas desinstalados nao voltam por script. Para reinstalar: baixar o instalador oficial em https://parsec.app/downloads (com aprovacao da pessoa, conferindo a assinatura).'
        Write-Host 'Os arquivos .reg da pasta de backup sao so registro do que existia: NAO importe (criariam entradas quebradas).'
    }

    Passo 'Resumo'
    Write-Host ("Erros: {0}" -f $script:erros)
} catch {
    Falha $_.Exception.Message
} finally {
    if ($script:erros -eq 0) { Write-Host 'FIM OK' } else { Write-Host ("FIM ERRO ({0} erro(s))" -f $script:erros) }
    Stop-Transcript | Out-Null
}
