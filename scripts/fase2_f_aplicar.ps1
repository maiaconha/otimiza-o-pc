# FASE 2, frente (f): aplicar mudancas APROVADAS pela pessoa. Nada roda sem escolher a opcao.
# Opcoes (use so as aprovadas):
#   -UrbanVPN       desinstala a Urban VPN pelo desinstalador oficial (MSI). A extensao "Urban VPN Proxy" do Opera GX sai a mao.
#   -Tailscale      desinstala o Tailscale pelo desinstalador oficial (MSI).
#   -Radmin         desinstala a Radmin VPN pelo desinstalador oficial (MSI).
#   -IISeMSMQ       desliga os recursos opcionais IIS, MSMQ, WAS e ativacao WCF (sem apagar os arquivos; da para religar).
#   -LDPlayerOrfao  remove o servico orfao LDPlayerENSvr (aponta para um .exe que nao existe).
#   -DryRun         so mostra o que faria, sem mudar nada.
# O desinstalador de cada programa abre a janela normal dele: a pessoa confirma la.
# Como rodar (a pessoa clica "Sim" no UAC), exemplo:
#   Start-Process powershell.exe -Verb RunAs -ArgumentList '-NoProfile -ExecutionPolicy Bypass -File "C:\OtimizacaoPC\scripts\fase2_f_aplicar.ps1" -UrbanVPN -DryRun'
param(
    [switch]$DryRun,
    [switch]$UrbanVPN,
    [switch]$Tailscale,
    [switch]$Radmin,
    [switch]$IISeMSMQ,
    [switch]$LDPlayerOrfao
)

$ErrorActionPreference = 'Stop'
$base = 'C:\OtimizacaoPC'
$ts = Get-Date -Format 'yyyyMMdd_HHmmss'
$bk = Join-Path $base "backups\f\$ts"
Start-Transcript -Path (Join-Path $base "logs\fase2_f_aplicar_$ts.log") | Out-Null
$falhou = $false

function Passo($t) { Write-Output ''; Write-Output "----- $t -----" }
function Executar([string]$descricao, [scriptblock]$acao) {
    if ($DryRun) { Write-Output "[DryRun] $descricao" } else { Write-Output "Executando: $descricao"; & $acao }
}
function AcharMsi([string]$padraoNome) {
    $chaves = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*', 'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*'
    Get-ItemProperty $chaves -ErrorAction SilentlyContinue |
        Where-Object { $_.DisplayName -match $padraoNome -and $_.PSChildName -match '^\{[0-9A-Fa-f-]{36}\}$' } |
        Select-Object -First 1
}
function Desinstalar([string]$rotulo, [string]$padraoNome, [string[]]$servicos, [string[]]$extra) {
    Passo "Desinstalar $rotulo"
    $app = AcharMsi $padraoNome
    if (-not $app) { Write-Output "$rotulo nao encontrado no registro de programas; nada a fazer."; return }
    $guid = $app.PSChildName
    Write-Output "Encontrado: $($app.DisplayName) $($app.DisplayVersion) | codigo $guid"
    if (-not $DryRun) {
        $pasta = Join-Path $bk $rotulo
        New-Item -ItemType Directory -Force -Path $pasta | Out-Null
        reg.exe export "$($app.PSPath -replace '^Microsoft.PowerShell.Core\\Registry::','')" (Join-Path $pasta 'desinstalador.reg') /y | Out-Null
        foreach ($s in $servicos) {
            if (Test-Path "HKLM:\SYSTEM\CurrentControlSet\Services\$s") {
                reg.exe export "HKLM\SYSTEM\CurrentControlSet\Services\$s" (Join-Path $pasta "servico_$s.reg") /y | Out-Null
                sc.exe qc $s | Out-File (Join-Path $pasta "servico_$s.txt") -Encoding UTF8
            }
        }
        $app | Format-List * | Out-File (Join-Path $pasta 'dados_programa.txt') -Encoding UTF8
    }
    $logMsi = Join-Path $base "logs\fase2_f_msi_${rotulo}_$ts.log"
    $argumentos = @('/x', $guid) + $extra + @('/l*v', "`"$logMsi`"")
    Executar "msiexec $($argumentos -join ' ')  (janela oficial do desinstalador; a pessoa confirma)" {
        $p = Start-Process msiexec.exe -ArgumentList $argumentos -Wait -PassThru
        Write-Output "Codigo de saida do msiexec: $($p.ExitCode) (0 = ok, 3010 = ok e pede reiniciar, 1602 = cancelado pela pessoa)"
        if ($p.ExitCode -notin 0, 3010, 1602, 1605) { throw "msiexec terminou com codigo $($p.ExitCode). Ver $logMsi" }
    }
}

try {
    $isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    Write-Output "Administrador: $isAdmin | DryRun: $DryRun"
    if (-not $isAdmin -and -not $DryRun) { throw 'Precisa ser aberto como administrador.' }

    # Nao rodar dentro de pacote MSIX (registro virtualizado)
    Add-Type -Namespace OtimPC -Name Pkg -MemberDefinition '[DllImport("kernel32.dll", CharSet=CharSet.Unicode)] public static extern int GetCurrentPackageFullName(ref int len, System.Text.StringBuilder name);' -ErrorAction SilentlyContinue
    $len = 0; $rc = [OtimPC.Pkg]::GetCurrentPackageFullName([ref]$len, $null)
    if ($rc -ne 15700) { throw "Este PowerShell esta dentro de um pacote de app (codigo $rc). Abra o PowerShell normal do Windows." }

    if (-not ($UrbanVPN -or $Tailscale -or $Radmin -or $IISeMSMQ -or $LDPlayerOrfao)) {
        Write-Output 'Nenhuma opcao escolhida. Use -UrbanVPN, -Tailscale, -Radmin, -IISeMSMQ e/ou -LDPlayerOrfao (com -DryRun para testar).'
    }

    Write-Output 'Lembrete: a regra do projeto pede ponto de restauracao antes de aplicar (o C: precisa de espaco livre).'
    try { $rp = Get-ComputerRestorePoint -ErrorAction Stop | Sort-Object SequenceNumber | Select-Object -Last 1; if ($rp) { Write-Output "Ultimo ponto de restauracao: $($rp.Description) em $($rp.CreationTime)" } else { Write-Output 'Nenhum ponto de restauracao encontrado.' } } catch { Write-Output "Nao foi possivel listar pontos de restauracao: $($_.Exception.Message)" }

    if (-not $DryRun) { New-Item -ItemType Directory -Force -Path $bk | Out-Null; Write-Output "Backup em: $bk" }

    # Medida antes (sem admin seria igual): portas em uso
    $ns = netstat -ano
    Write-Output ("Antes: TIME_WAIT total {0}, TIME_WAIT para porta 53 {1}, UDP abertos {2}" -f @($ns | Where-Object { $_ -match 'TIME_WAIT' }).Count, @($ns | Where-Object { $_ -match ':53\s+TIME_WAIT' }).Count, @($ns | Where-Object { $_ -match '^\s*UDP' }).Count)

    if ($UrbanVPN) {
        if (-not $DryRun) {
            New-Item -ItemType Directory -Force -Path (Join-Path $bk 'UrbanVPN') | Out-Null
            reg.exe export 'HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Run' (Join-Path $bk 'UrbanVPN\Run_HKLM.reg') /y | Out-Null
        }
        Desinstalar 'UrbanVPN' '^UrbanVPN' @('UrbanVPN-Service', 'UrbanVPN-Updater') @('AI_UNINSTALLER_CTP=1')
        Write-Output 'FALTA A MAO: no Opera GX, abrir opera://extensions e remover "Urban VPN Proxy" (5.15.0). O script nao mexe no navegador.'
    }
    if ($Tailscale) { Desinstalar 'Tailscale' '^Tailscale' @('Tailscale') @() }
    if ($Radmin) {
        if (-not $DryRun) {
            New-Item -ItemType Directory -Force -Path (Join-Path $bk 'Radmin') | Out-Null
            reg.exe export 'HKLM\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Run' (Join-Path $bk 'Radmin\Run_HKLM_WOW64.reg') /y | Out-Null
        }
        Desinstalar 'Radmin' '^Radmin VPN' @('RvControlSvc', 'RvNetMP60') @()
    }

    if ($IISeMSMQ) {
        Passo 'Desligar IIS, MSMQ, WAS e ativacao WCF (recursos opcionais)'
        $padrao = '^(IIS-|MSMQ-|WAS-|WCF-HTTP-Activation|WCF-NonHTTP-Activation|WCF-TCP-Activation45|WCF-Pipe-Activation45|WCF-MSMQ-Activation45|WCF-HTTP-Activation45)'
        $lig = @(Get-WindowsOptionalFeature -Online | Where-Object { $_.State -eq 'Enabled' -and $_.FeatureName -match $padrao })
        if ($lig.Count -eq 0) { Write-Output 'Nenhum desses recursos esta ligado.' }
        else {
            # ordem: WCF, depois MSMQ, depois IIS, por ultimo WAS
            $ordem = $lig | Sort-Object @{ Expression = { if ($_.FeatureName -like 'WCF-*') { 0 } elseif ($_.FeatureName -like 'MSMQ-*') { 1 } elseif ($_.FeatureName -like 'IIS-*') { 2 } else { 3 } } }, FeatureName
            if (-not $DryRun) {
                $ordem | ForEach-Object { $_.FeatureName } | Set-Content -Path (Join-Path $bk 'recursos_desligados.txt') -Encoding UTF8
                Get-WindowsOptionalFeature -Online | Where-Object { $_.State -eq 'Enabled' } | ForEach-Object { $_.FeatureName } | Set-Content -Path (Join-Path $bk 'recursos_ligados_antes.txt') -Encoding UTF8
                foreach ($s in 'W3SVC', 'WAS', 'MSMQ', 'NetMsmqActivator', 'NetPipeActivator', 'NetTcpActivator') { sc.exe qc $s | Out-File (Join-Path $bk "servico_$s.txt") -Encoding UTF8 }
            }
            foreach ($f in $ordem) {
                $atual = Get-WindowsOptionalFeature -Online -FeatureName $f.FeatureName
                if ($atual.State -ne 'Enabled') { Write-Output "$($f.FeatureName) ja desligado (por dependencia)."; continue }
                Executar "Disable-WindowsOptionalFeature -Online -FeatureName $($f.FeatureName) -NoRestart" { Disable-WindowsOptionalFeature -Online -FeatureName $f.FeatureName -NoRestart | Out-Null }
            }
            Write-Output 'Reinicie o PC depois para concluir.'
        }
    }

    if ($LDPlayerOrfao) {
        Passo 'Remover servico orfao LDPlayerENSvr'
        $k = 'HKLM:\SYSTEM\CurrentControlSet\Services\LDPlayerENSvr'
        if (-not (Test-Path $k)) { Write-Output 'Servico nao existe; nada a fazer.' }
        else {
            $img = (Get-ItemProperty $k).ImagePath
            $exe = if ($img -match '^"([^"]+)"') { $matches[1] } else { ($img -split ' ')[0] }
            Write-Output "ImagePath: $img"
            if (Test-Path -LiteralPath $exe) { Write-Output 'O executavel EXISTE: o servico nao e orfao. Nada sera feito.' }
            else {
                if (-not $DryRun) { reg.exe export 'HKLM\SYSTEM\CurrentControlSet\Services\LDPlayerENSvr' (Join-Path $bk 'servico_LDPlayerENSvr.reg') /y | Out-Null }
                Executar 'sc.exe delete LDPlayerENSvr' { sc.exe delete LDPlayerENSvr | Out-Host; if ($LASTEXITCODE -ne 0) { throw "sc.exe delete retornou $LASTEXITCODE" } }
            }
        }
    }

    $ns = netstat -ano
    Write-Output ("Depois: TIME_WAIT total {0}, TIME_WAIT para porta 53 {1}, UDP abertos {2}" -f @($ns | Where-Object { $_ -match 'TIME_WAIT' }).Count, @($ns | Where-Object { $_ -match ':53\s+TIME_WAIT' }).Count, @($ns | Where-Object { $_ -match '^\s*UDP' }).Count)
} catch {
    $falhou = $true
    Write-Output "ERRO: $($_.Exception.Message)"
}

if ($falhou) { Write-Output 'FIM ERRO' } else { Write-Output 'FIM OK' }
Stop-Transcript | Out-Null
