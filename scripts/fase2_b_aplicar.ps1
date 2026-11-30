# FASE 2 (b) - aplicar mudancas aprovadas (software de controle e acesso remoto sem uso)
# Uso (elevado):  powershell.exe -NoProfile -ExecutionPolicy Bypass -File C:\OtimizacaoPC\scripts\fase2_b_aplicar.ps1 -DryRun
#                 powershell.exe -NoProfile -ExecutionPolicy Bypass -File C:\OtimizacaoPC\scripts\fase2_b_aplicar.ps1 -ConfirmoPontoDeRestauracao
# Itens: ScpToolkit, HidCerberus, Parsec, SunshineManual (padrao) e HidGuardianCompleto (opcional).
# Nao mexe em anti-cheat (Vanguard, Easy Anti-Cheat), Defender, firewall, UAC, VBS, Windows Update.
param(
    [switch]$DryRun,
    [ValidateSet('ScpToolkit','HidCerberus','Parsec','SunshineManual','HidGuardianCompleto')]
    [string[]]$Itens = @('ScpToolkit','HidCerberus','Parsec','SunshineManual'),
    [switch]$ConfirmoPontoDeRestauracao
)

# 'Continue' de proposito: no PowerShell 5.1, 'Stop' + redirecionar stderr de programas (sc, reg, schtasks)
# vira erro fatal. Os cmdlets importantes usam -ErrorAction Stop e as falhas usam throw.
$ErrorActionPreference = 'Continue'
$ts     = Get-Date -Format 'yyyyMMdd_HHmmss'
$raiz   = 'C:\OtimizacaoPC'
$logDir = Join-Path $raiz 'logs'
$modo   = if ($DryRun) { 'DRYRUN' } else { 'APLICAR' }
$log    = Join-Path $logDir ("fase2_b_aplicar_{0}_{1}.log" -f $modo, $ts)
$bk     = Join-Path $raiz ("backups\b\{0}" -f $ts)
New-Item -ItemType Directory -Force -Path $logDir | Out-Null
Start-Transcript -Path $log | Out-Null

$script:erros  = 0
$script:avisos = 0
$estado = @{ Data = $ts; DryRun = [bool]$DryRun; ItensPedidos = ($Itens -join ','); Itens = @{} }

function Passo([string]$msg) { Write-Host ''; Write-Host ("=== {0} ===" -f $msg) }
function Aviso([string]$msg) { $script:avisos++; Write-Host ("AVISO: {0}" -f $msg) }
function Falha([string]$msg) { $script:erros++;  Write-Host ("ERRO: {0}" -f $msg) }

function Salvar-Estado {
    if ($DryRun) { return }
    $estado | ConvertTo-Json -Depth 6 | Out-File -FilePath (Join-Path $bk 'estado.json') -Encoding utf8 -ErrorAction Stop
}

function Ler-Servico([string]$nome) {
    $k = "HKLM:\SYSTEM\CurrentControlSet\Services\$nome"
    if (-not (Test-Path -LiteralPath $k)) { return $null }
    $p = Get-ItemProperty -LiteralPath $k
    $d = 0
    if ($p.PSObject.Properties['DelayedAutostart']) { $d = [int]$p.DelayedAutostart }
    return @{ Nome = $nome; Start = [int]$p.Start; DelayedAutostart = $d; ImagePath = [string]$p.ImagePath }
}

function Backup-Chave([string]$chaveReg, [string]$arquivo) {
    # chaveReg no formato HKLM\...
    if ($DryRun) { Write-Host ("[DRYRUN] salvaria {0} em {1}" -f $chaveReg, $arquivo); return $true }
    if (-not (Test-Path -LiteralPath ("Registry::" + $chaveReg))) { Write-Host ("(chave nao existe: {0})" -f $chaveReg); return $false }
    $null = & reg.exe export $chaveReg $arquivo /y 2>&1
    if ($LASTEXITCODE -ne 0) { throw ("reg export falhou: {0}" -f $chaveReg) }
    Write-Host ("Backup: {0}" -f $arquivo)
    return $true
}

function Backup-Servico([string]$nome) {
    $info = Ler-Servico $nome
    if (-not $info) { Write-Host ("Servico {0} nao existe." -f $nome); return $null }
    $base = Join-Path $bk ("servico_" + ($nome -replace '[^\w\.-]', '_'))
    [void](Backup-Chave ("HKLM\SYSTEM\CurrentControlSet\Services\" + $nome) ($base + '.reg'))
    if (-not $DryRun) { (& sc.exe qc $nome 5000) | Out-File -FilePath ($base + '.sc_qc.txt') -Encoding utf8 }
    Write-Host ("{0}: Start={1} DelayedAutostart={2}" -f $nome, $info.Start, $info.DelayedAutostart)
    return $info
}

function Sc-Config([string]$nome, [string]$inicio) {
    if ($DryRun) { Write-Host ("[DRYRUN] sc.exe config {0} start= {1}" -f $nome, $inicio); return }
    $out = & sc.exe config $nome start= $inicio 2>&1
    if ($LASTEXITCODE -ne 0) { Falha ("sc config {0} start= {1} -> codigo {2}: {3}" -f $nome, $inicio, $LASTEXITCODE, ($out -join ' ')) }
    else { Write-Host ("OK: {0} agora com inicio '{1}'" -f $nome, $inicio) }
}

function Sc-Parar([string]$nome) {
    if ($DryRun) { Write-Host ("[DRYRUN] sc.exe stop {0}" -f $nome); return }
    $out = & sc.exe stop $nome 2>&1
    if ($LASTEXITCODE -eq 0 -or $LASTEXITCODE -eq 1062) { Write-Host ("OK: {0} parado (ou ja estava parado)" -f $nome) }
    else { Aviso ("sc stop {0} -> codigo {1}: {2}" -f $nome, $LASTEXITCODE, ($out -join ' ')) }
}

function Esperar-Remocao([string]$chaveArp, [int]$minutos) {
    $limite = (Get-Date).AddMinutes($minutos)
    while ((Get-Date) -lt $limite) {
        if (-not (Test-Path -LiteralPath $chaveArp)) { return $true }
        Start-Sleep -Seconds 5
    }
    return (-not (Test-Path -LiteralPath $chaveArp))
}

try {
    Passo ("FASE 2 (b) - modo {0} - itens: {1}" -f $modo, ($Itens -join ', '))

    # 1. Fora de pacote MSIX (15700 = APPMODEL_ERROR_NO_PACKAGE)
    Add-Type -Namespace OtimPC -Name Pkg -MemberDefinition '[DllImport("kernel32.dll", CharSet=CharSet.Unicode)] public static extern int GetCurrentPackageFullName(ref int len, System.Text.StringBuilder name);'
    $len = 0
    $rc = [OtimPC.Pkg]::GetCurrentPackageFullName([ref]$len, $null)
    Write-Host ("GetCurrentPackageFullName = {0}" -f $rc)
    if ($rc -ne 15700) { throw "Este PowerShell esta dentro de um pacote MSIX. Abortado para nao gravar numa copia virtual do registro." }

    # 2. Administrador (so exigido fora do DryRun)
    $admin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    Write-Host ("Administrador: {0}" -f $admin)
    if (-not $DryRun -and -not $admin) { throw "Rode elevado (botao Sim no UAC)." }

    # 3. Ponto de restauracao (regra do projeto)
    if (-not $DryRun) {
        $temPonto = $false
        try {
            $rp = Get-ComputerRestorePoint -ErrorAction Stop | Sort-Object SequenceNumber -Descending | Select-Object -First 1
            if ($rp) {
                $dt = [Management.ManagementDateTimeConverter]::ToDateTime($rp.CreationTime)
                Write-Host ("Ultimo ponto de restauracao: {0} ({1})" -f $dt, $rp.Description)
                if ($dt -gt (Get-Date).AddHours(-24)) { $temPonto = $true }
            }
        } catch { Write-Host ("Nao deu para ler os pontos de restauracao (WMI): {0}" -f $_.Exception.Message) }
        if (-not $temPonto -and -not $ConfirmoPontoDeRestauracao) {
            throw "Nenhum ponto de restauracao das ultimas 24 h foi encontrado. Crie um (FASE 4) e rode de novo; se ja criou e o WMI nao mostra, use -ConfirmoPontoDeRestauracao."
        }
        New-Item -ItemType Directory -Force -Path $bk | Out-Null
        Write-Host ("Pasta de backup: {0}" -f $bk)
    }

    # Ordem fixa (HidCerberus antes de HidGuardianCompleto)
    $ordem = @('ScpToolkit','HidCerberus','HidGuardianCompleto','Parsec','SunshineManual') | Where-Object { $Itens -contains $_ }

    foreach ($item in $ordem) {
        try {
            switch ($item) {

                'ScpToolkit' {
                    Passo 'ScpToolkit (Ds3Service sem ScpVBus, ScpTrayApp no logon, tarefa ScpUpdater)'
                    $guid = '{1EA84ED4-28D4-4836-BF8B-0E31BF1704C5}'
                    $arp  = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\$guid"
                    $lnk  = Join-Path $env:ProgramData 'Microsoft\Windows\Start Menu\Programs\StartUp\ScpToolkit Tray Notifications.lnk'
                    $reg  = @{}
                    $svc  = Backup-Servico 'Ds3Service'
                    $reg.Ds3Service = $svc
                    [void](Backup-Chave ("HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\" + $guid) (Join-Path $bk 'arp_ScpToolkit.reg'))
                    $tarefaExiste = $false
                    $null = & schtasks.exe /query /tn '\ScpUpdater' 2>&1
                    if ($LASTEXITCODE -eq 0) {
                        $tarefaExiste = $true
                        if (-not $DryRun) { (& schtasks.exe /query /tn '\ScpUpdater' /xml) | Out-File -FilePath (Join-Path $bk 'tarefa_ScpUpdater.xml') -Encoding unicode }
                    }
                    if ((Test-Path -LiteralPath $lnk) -and -not $DryRun) { Copy-Item -LiteralPath $lnk -Destination (Join-Path $bk 'ScpToolkit Tray Notifications.lnk') -Force }
                    $reg.TarefaExistia = $tarefaExiste
                    $reg.TarefaDesativadaPeloScript = $false

                    # Passo seguro primeiro: servico que nunca funciona fica Desativado
                    if ($svc) { Sc-Config 'Ds3Service' 'disabled' }

                    if (Test-Path -LiteralPath $arp) {
                        $msiLog = Join-Path $logDir ("fase2_b_scptoolkit_msi_{0}.log" -f $ts)
                        if ($DryRun) {
                            Write-Host ("[DRYRUN] msiexec.exe /x {0} /qb /norestart /l*v {1}" -f $guid, $msiLog)
                        } else {
                            Write-Host 'Desinstalando pelo MSI oficial (janela de progresso do Windows Installer)...'
                            $p = Start-Process -FilePath 'msiexec.exe' -ArgumentList @('/x', $guid, '/qb', '/norestart', '/l*v', ('"{0}"' -f $msiLog)) -Wait -PassThru -ErrorAction Stop
                            Write-Host ("msiexec terminou com codigo {0} (0 = ok, 3010 = ok e pede reinicio, 1605 = nao instalado)" -f $p.ExitCode)
                            if (@(0, 3010, 1605) -notcontains $p.ExitCode) { Falha ("Desinstalacao do ScpToolkit falhou (codigo {0}). Ds3Service ficou Desativado. Log: {1}" -f $p.ExitCode, $msiLog) }
                            $reg.MsiCodigo = $p.ExitCode
                        }
                    } else {
                        Write-Host 'ScpToolkit nao aparece mais em Programas instalados.'
                    }

                    if (-not $DryRun) {
                        Write-Host ("Sobrou entrada em Programas: {0}" -f (Test-Path -LiteralPath $arp))
                        Write-Host ("Sobrou servico Ds3Service: {0}" -f [bool](Ler-Servico 'Ds3Service'))
                        Write-Host ("Sobrou atalho de inicializacao: {0}" -f (Test-Path -LiteralPath $lnk))
                        $null = & schtasks.exe /query /tn '\ScpUpdater' 2>&1
                        if ($LASTEXITCODE -eq 0) {
                            Write-Host 'A tarefa \ScpUpdater continua existindo: sera desativada (nao apagada).'
                            $out = & schtasks.exe /change /tn '\ScpUpdater' /disable 2>&1
                            if ($LASTEXITCODE -eq 0) { $reg.TarefaDesativadaPeloScript = $true; Write-Host 'OK: tarefa \ScpUpdater desativada.' }
                            else { Aviso ("Nao deu para desativar a tarefa \ScpUpdater: {0}" -f ($out -join ' ')) }
                        }
                        if (Test-Path -LiteralPath $lnk) { Aviso ("O atalho '{0}' ficou. Pode ser desligado em Gerenciador de Tarefas > Aplicativos de inicializacao." -f $lnk) }
                        $tray = Get-Process -Name 'ScpTrayApp' -ErrorAction SilentlyContinue
                        if ($tray) { Aviso 'ScpTrayApp ainda aberto; some no proximo reinicio.' }
                    } else {
                        Write-Host ("[DRYRUN] tarefa \ScpUpdater existe: {0}; atalho existe: {1}" -f $tarefaExiste, (Test-Path -LiteralPath $lnk))
                    }
                    $estado.Itens.ScpToolkit = $reg
                }

                'HidCerberus' {
                    Passo 'HidCerberus.Srv (servico sem uso do HidGuardian, roda do D:)'
                    $svc = Backup-Servico 'HidCerberus.Srv'
                    if ($svc) {
                        Sc-Config 'HidCerberus.Srv' 'disabled'
                        Sc-Parar 'HidCerberus.Srv'
                        $estado.Itens.HidCerberus = @{ Servico = $svc }
                    } else {
                        Write-Host 'Nada a fazer.'
                    }
                }

                'HidGuardianCompleto' {
                    Passo 'HidGuardian completo (passos do desinstalador oficial do BetterJoy)'
                    $dir    = 'D:\BetterJoy\Drivers\HIDGuardian\_drivers'
                    $devcon = Join-Path $dir 'devcon.exe'
                    $cerb   = Join-Path $dir 'HidCerberus.Srv\HidCerberus.Srv.exe'
                    $classe = 'HKLM\SYSTEM\CurrentControlSet\Control\Class\{745a17a0-74d3-11d0-b6fe-00a0c90f57da}'
                    if (-not (Test-Path -LiteralPath $devcon) -or -not (Test-Path -LiteralPath $cerb)) { throw "Arquivos do desinstalador oficial nao encontrados em $dir (HD D: com defeito?)." }
                    $antes = (Get-ItemProperty -LiteralPath ("Registry::" + $classe)).UpperFilters
                    Write-Host ("UpperFilters da classe HID antes: {0}" -f ($antes -join ','))
                    [void](Backup-Chave $classe (Join-Path $bk 'classe_HIDClass.reg'))
                    $sg = Backup-Servico 'HidGuardian'
                    $sc = Backup-Servico 'HidCerberus.Srv'
                    $estado.Itens.HidGuardianCompleto = @{ UpperFiltersAntes = @($antes); HidGuardian = $sg; HidCerberus = $sc }
                    if ($DryRun) {
                        Write-Host ("[DRYRUN] {0} uninstall" -f $cerb)
                        Write-Host ("[DRYRUN] {0} remove Root\HidGuardian" -f $devcon)
                        Write-Host ("[DRYRUN] {0} classfilter HIDClass upper !HidGuardian" -f $devcon)
                    } else {
                        Push-Location (Split-Path $cerb)
                        try { $o = & $cerb uninstall 2>&1; Write-Host ($o -join "`n"); Write-Host ("HidCerberus uninstall -> codigo {0}" -f $LASTEXITCODE) } finally { Pop-Location }
                        $o = & $devcon remove 'Root\HidGuardian' 2>&1; Write-Host ($o -join "`n")
                        $o = & $devcon classfilter HIDClass upper '!HidGuardian' 2>&1; Write-Host ($o -join "`n")
                        $depois = (Get-ItemProperty -LiteralPath ("Registry::" + $classe)).UpperFilters
                        Write-Host ("UpperFilters da classe HID depois: '{0}'" -f ($depois -join ','))
                        if ($depois -contains 'HidGuardian') { Falha 'HidGuardian continua no UpperFilters da classe HID.' }
                        else { Write-Host 'OK: filtro removido da classe HID. Reinicie o PC.' }
                    }
                }

                'Parsec' {
                    Passo 'Parsec (sem uso desde 13/08/2026): 3 desinstaladores oficiais'
                    $alvos = @(
                        @{ Nome = 'Parsec';                             Arp = 'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\Parsec'; Reg = 'HKLM\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\Parsec' },
                        @{ Nome = 'Parsec Virtual Display Driver';      Arp = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\ParsecVDD';         Reg = 'HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\ParsecVDD' },
                        @{ Nome = 'Parsec Virtual USB Adapter Driver';  Arp = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\ParsecVUD';         Reg = 'HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\ParsecVUD' }
                    )
                    $reg = @{ Servicos = @{} ; Resultado = @{} }
                    foreach ($s in 'Parsec', 'parsecvusba', 'parsecvirtualds') { $reg.Servicos[$s] = Backup-Servico $s }
                    foreach ($a in $alvos) {
                        $arq = Join-Path $bk ("arp_" + ($a.Nome -replace '[^\w]', '_') + '.reg')
                        [void](Backup-Chave $a.Reg $arq)
                        if (-not (Test-Path -LiteralPath $a.Arp)) { Write-Host ("{0}: ja desinstalado." -f $a.Nome); $reg.Resultado[$a.Nome] = 'ausente'; continue }
                        $us = (Get-ItemProperty -LiteralPath $a.Arp).UninstallString
                        $exe = $us.Trim('"')
                        if (-not (Test-Path -LiteralPath $exe)) { Falha ("{0}: desinstalador nao encontrado: {1}" -f $a.Nome, $us); $reg.Resultado[$a.Nome] = 'sem desinstalador'; continue }
                        $sig = Get-AuthenticodeSignature -LiteralPath $exe
                        Write-Host ("{0}: {1} (assinatura {2})" -f $a.Nome, $exe, $sig.Status)
                        if ($DryRun) { Write-Host ("[DRYRUN] abriria o desinstalador oficial e esperaria ate 15 min") ; continue }
                        Write-Host 'Abrindo o desinstalador oficial. Siga a janela dele; o script espera terminar.'
                        Start-Process -FilePath $exe -WorkingDirectory (Split-Path $exe) -ErrorAction Stop | Out-Null
                        if (Esperar-Remocao $a.Arp 15) { Write-Host ("OK: {0} desinstalado." -f $a.Nome); $reg.Resultado[$a.Nome] = 'desinstalado' }
                        else { Aviso ("{0}: depois de 15 min ainda aparece em Programas. Confira a janela do desinstalador." -f $a.Nome); $reg.Resultado[$a.Nome] = 'pendente' }
                    }
                    if (-not $DryRun) {
                        foreach ($s in 'Parsec', 'parsecvusba', 'parsecvirtualds') { Write-Host ("Servico {0} ainda existe: {1}" -f $s, [bool](Ler-Servico $s)) }
                        Write-Host 'Pode ser preciso reiniciar para o driver virtual sair.'
                    }
                    $estado.Itens.Parsec = $reg
                }

                'SunshineManual' {
                    Passo 'Sunshine: servico de Automatico para Manual'
                    $svc = Backup-Servico 'SunshineService'
                    if ($svc) {
                        if ($svc.Start -eq 3) { Write-Host 'Ja esta Manual.' } else { Sc-Config 'SunshineService' 'demand' }
                        $estado.Itens.SunshineManual = @{ Servico = $svc }
                    } else { Write-Host 'Nada a fazer.' }
                }
            }
        } catch {
            Falha ("Item {0}: {1}" -f $item, $_.Exception.Message)
        }
        Salvar-Estado
    }

    Passo 'Resumo'
    Write-Host ("Erros: {0} | Avisos: {1}" -f $script:erros, $script:avisos)
    if (-not $DryRun) { Write-Host ("Backup e estado em: {0}" -f $bk); Write-Host 'Para desfazer: scripts\fase2_b_reverter.ps1' }
} catch {
    Falha $_.Exception.Message
} finally {
    if ($script:erros -eq 0) { Write-Host 'FIM OK' } else { Write-Host ("FIM ERRO ({0} erro(s))" -f $script:erros) }
    Stop-Transcript | Out-Null
}
