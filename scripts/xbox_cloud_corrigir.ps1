# Xbox Cloud Gaming com tela preta no app Xbox. Precisa de administrador (exceto -DryRun).
# Causa encontrada em 2026-11-10:
#   - Relogio do PC 476 s atrasado. O servico Hora do Windows (W32Time) esta Desativado desde 18/10/2026
#     e configurado como NoSync (imagem X-Lite), entao o relogio nunca e corrigido.
#   - O app Xbox nao consegue o token assinado do Xbox Live (GetTokenAndSignatureSilentlyAsync 0x80070057),
#     nao baixa a configuracao do Cloud Gaming (AppConfigRequestFetchIfNeededError 0x80070057) e o player fica preto.
# O que faz (com backup antes e conferencia depois):
#   1. Ponto de restauracao (scripts\ponto_restauracao.ps1). Se falhar, nao aplica nada.
#   2. Backup: reg export da chave W32Time e tipo de inicio dos servicos mexidos.
#   3. Hora do Windows: W32Time Automatico, NTP time.windows.com, sincroniza agora e mede a diferenca.
#      Se o NTP nao responder, acerta a hora pelo cabecalho Date de https://www.microsoft.com.
#   4. Servicos Xbox Live (dica que a pessoa trouxe): XblAuthManager, XblGameSave e XboxNetApiSvc em Automatico e iniciados.
#   5. Fecha o app Xbox e reinicia GamingServices e GamingServicesNet, para pedirem token novo com a hora certa.
# Reverter: xbox_cloud_reverter.ps1 -Pasta backups\xbox_cloud\<data>
param([switch]$DryRun)

$ErrorActionPreference = 'Stop'
$raiz = 'C:\OtimizacaoPC'
$ts = Get-Date -Format 'yyyyMMdd_HHmmss'
$modo = if ($DryRun) { 'DRYRUN' } else { 'APLICAR' }
Start-Transcript -Path "$raiz\logs\xbox_cloud_corrigir_${modo}_$ts.log" -Force | Out-Null
$bk = "$raiz\backups\xbox_cloud\$ts"
$servicosXbox = 'XblAuthManager', 'XblGameSave', 'XboxNetApiSvc'
$falhas = 0
$ok = $false

function Acao([string]$descricao, [scriptblock]$bloco) {
    if ($DryRun) { "[DRYRUN] $descricao"; return }
    try { & $bloco; "OK    $descricao" } catch { $script:falhas++; "FALHA $descricao -> $($_.Exception.Message)" }
}
function Diferenca {
    # Segundos que o relogio do PC esta adiantado (+) ou atrasado (-) em relacao ao servidor.
    try {
        $r = Invoke-WebRequest -Uri 'https://www.microsoft.com' -Method Head -UseBasicParsing -TimeoutSec 15
        $srv = [DateTime]::Parse($r.Headers['Date']).ToUniversalTime()
        return [math]::Round(((Get-Date).ToUniversalTime() - $srv).TotalSeconds, 1)
    } catch { return $null }
}
function EstadoServicos {
    foreach ($n in @('W32Time') + $servicosXbox + @('GamingServices', 'GamingServicesNet')) {
        $c = Get-CimInstance Win32_Service -Filter "Name='$n'"
        [pscustomobject]@{ Nome = $n; Inicio = $c.StartMode; Estado = $c.State }
    }
}

try {
    "Modo: $modo"
    $id = [Security.Principal.WindowsIdentity]::GetCurrent()
    $admin = (New-Object Security.Principal.WindowsPrincipal $id).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    "Usuario: $($id.Name) | Administrador: $admin"
    if (-not $DryRun -and -not $admin) { throw 'Precisa rodar como administrador.' }

    # ---------- estado antes ----------
    $par = Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Services\W32Time\Parameters'
    $difAntes = Diferenca
    '=== Estado antes ==='
    "Relogio: diferenca para o servidor = $difAntes s (negativo = atrasado)"
    "W32Time Type=$($par.Type) NtpServer=$($par.NtpServer)"
    EstadoServicos | Format-Table -AutoSize | Out-String

    if (-not $DryRun) {
        '=== Ponto de restauracao ==='
        & "$raiz\scripts\ponto_restauracao.ps1" -Descricao 'OtimizacaoPC antes do ajuste Xbox Cloud (hora e servicos)'
        $rp = Get-ComputerRestorePoint | Sort-Object SequenceNumber -Descending | Select-Object -First 1
        if (-not $rp -or $rp.Description -notmatch 'Xbox Cloud') { throw 'Ponto de restauracao nao confirmado. Nada foi aplicado.' }
        "Ponto confirmado: n. $($rp.SequenceNumber)"

        '=== Backup ==='
        New-Item -ItemType Directory -Force -Path $bk | Out-Null
        & reg.exe export 'HKLM\SYSTEM\CurrentControlSet\Services\W32Time' "$bk\W32Time.reg" /y | Out-Null
        if (-not (Test-Path "$bk\W32Time.reg")) { throw 'Backup do registro do W32Time falhou.' }
        $antes = [ordered]@{ Criado = (Get-Date).ToString('s'); DiferencaSegundos = $difAntes; Servicos = @(EstadoServicos) }
        $antes | ConvertTo-Json -Depth 4 | Out-File "$bk\estado_antes.json" -Encoding utf8
        "Backup em $bk"
    }

    '=== 1. Hora do Windows ==='
    Acao 'W32Time: inicio Automatico' { Set-Service -Name W32Time -StartupType Automatic }
    Acao 'W32Time: iniciar' { Start-Service -Name W32Time; Start-Sleep -Seconds 2 }
    Acao 'W32Time: NTP time.windows.com (sincronizacao automatica)' {
        $o = & w32tm.exe /config /manualpeerlist:'time.windows.com,0x9' /syncfromflags:manual /reliable:no /update 2>&1
        if ($LASTEXITCODE -ne 0) { throw ($o -join ' ') }
    }
    Acao 'W32Time: sincronizar agora' {
        Start-Sleep -Seconds 2
        $o = & w32tm.exe /resync /force 2>&1
        ($o -join ' ')
        Start-Sleep -Seconds 3
        $d = Diferenca
        "Diferenca depois do NTP: $d s"
        if ($null -ne $d -and [math]::Abs($d) -gt 5) {
            'NTP nao corrigiu: acertando pela hora do servidor HTTPS.'
            $r = Invoke-WebRequest -Uri 'https://www.microsoft.com' -Method Head -UseBasicParsing -TimeoutSec 15
            Set-Date -Date ([DateTime]::Parse($r.Headers['Date']).ToLocalTime()) | Out-Null
            "Diferenca depois do acerto: $(Diferenca) s"
        }
    }

    '=== 2. Servicos Xbox Live ==='
    foreach ($s in $servicosXbox) {
        Acao "${s}: inicio Automatico" { Set-Service -Name $s -StartupType Automatic }
        Acao "${s}: iniciar" { Start-Service -Name $s }
    }

    '=== 3. App Xbox e Gaming Services ==='
    Acao 'Fechar app Xbox (XboxPcApp, XboxPcAppFT, XboxPcTray)' {
        Get-Process -Name XboxPcApp, XboxPcAppFT, XboxPcTray -ErrorAction SilentlyContinue | Stop-Process -Force
        Start-Sleep -Seconds 2
    }
    Acao 'Reiniciar GamingServices e GamingServicesNet' {
        Restart-Service -Name GamingServicesNet -Force
        Restart-Service -Name GamingServices -Force
        Start-Sleep -Seconds 3
    }

    if (-not $DryRun) {
        '=== Estado depois ==='
        "Relogio: diferenca para o servidor = $(Diferenca) s"
        $p2 = Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Services\W32Time\Parameters'
        "W32Time Type=$($p2.Type) NtpServer=$($p2.NtpServer)"
        EstadoServicos | Format-Table -AutoSize | Out-String
        & w32tm.exe /query /status 2>&1 | Select-Object -First 8
    }
    $ok = ($falhas -eq 0)
} catch {
    "ERRO: $($_.Exception.Message)"
}
"Falhas: $falhas"
if ($ok) { "`nFIM OK" } else { "`nFIM ERRO" }
Stop-Transcript | Out-Null
