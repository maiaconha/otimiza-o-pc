# FASE 2, frente (f): reverter o que fase2_f_aplicar.ps1 fez, a partir do backup em C:\OtimizacaoPC\backups\f\<data>.
# O que da para reverter por script:
#   - recursos IIS/MSMQ/WAS/WCF desligados  -> religa os mesmos recursos
#   - servico orfao LDPlayerENSvr removido   -> reimporta a chave do servico (vale apos reiniciar)
# O que NAO da para reverter por script: programas desinstalados (Urban VPN, Tailscale, Radmin VPN).
#   Para voltar, a pessoa baixa de novo do site oficial de cada um (regra 6 do projeto: nome, origem, tamanho, assinatura).
# Uso (a pessoa clica "Sim" no UAC):
#   Start-Process powershell.exe -Verb RunAs -ArgumentList '-NoProfile -ExecutionPolicy Bypass -File "C:\OtimizacaoPC\scripts\fase2_f_reverter.ps1" -DryRun'
# Por padrao usa o backup mais recente; para escolher: -Backup "C:\OtimizacaoPC\backups\f\20261109_150000"
param([switch]$DryRun, [string]$Backup)

$ErrorActionPreference = 'Stop'
$base = 'C:\OtimizacaoPC'
$ts = Get-Date -Format 'yyyyMMdd_HHmmss'
Start-Transcript -Path (Join-Path $base "logs\fase2_f_reverter_$ts.log") | Out-Null
$falhou = $false

function Executar([string]$descricao, [scriptblock]$acao) {
    if ($DryRun) { Write-Output "[DryRun] $descricao" } else { Write-Output "Executando: $descricao"; & $acao }
}

try {
    $isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    Write-Output "Administrador: $isAdmin | DryRun: $DryRun"
    if (-not $isAdmin -and -not $DryRun) { throw 'Precisa ser aberto como administrador.' }

    if (-not $Backup) {
        $ult = Get-ChildItem (Join-Path $base 'backups\f') -Directory -ErrorAction SilentlyContinue | Where-Object { $_.Name -match '^\d{8}_\d{6}$' } | Sort-Object Name | Select-Object -Last 1
        if (-not $ult) { throw 'Nenhum backup encontrado em backups\f.' }
        $Backup = $ult.FullName
    }
    if (-not (Test-Path $Backup)) { throw "Backup nao encontrado: $Backup" }
    Write-Output "Usando backup: $Backup"

    # 1. Religar recursos opcionais
    $lista = Join-Path $Backup 'recursos_desligados.txt'
    if (Test-Path $lista) {
        $nomes = @(Get-Content $lista | Where-Object { $_.Trim() })
        # ordem inversa: WAS e IIS primeiro, WCF por ultimo
        [array]::Reverse($nomes)
        foreach ($n in $nomes) {
            $atual = Get-WindowsOptionalFeature -Online -FeatureName $n -ErrorAction SilentlyContinue
            if ($atual -and $atual.State -eq 'Enabled') { Write-Output "$n ja esta ligado."; continue }
            Executar "Enable-WindowsOptionalFeature -Online -FeatureName $n -All -NoRestart" { Enable-WindowsOptionalFeature -Online -FeatureName $n -All -NoRestart | Out-Null }
        }
        Write-Output 'Reinicie o PC para concluir.'
    } else { Write-Output 'Sem lista de recursos desligados neste backup.' }

    # 2. Servico LDPlayerENSvr
    $reg = Join-Path $Backup 'servico_LDPlayerENSvr.reg'
    if (Test-Path $reg) {
        if (Test-Path 'HKLM:\SYSTEM\CurrentControlSet\Services\LDPlayerENSvr') { Write-Output 'LDPlayerENSvr ja existe; nada a fazer.' }
        else { Executar "reg import $reg" { reg.exe import "$reg"; if ($LASTEXITCODE -ne 0) { throw "reg import retornou $LASTEXITCODE" } }; Write-Output 'O servico volta a aparecer depois de reiniciar.' }
    }

    # 3. Programas desinstalados: so instrucao
    foreach ($p in 'UrbanVPN', 'Tailscale', 'Radmin') {
        if (Test-Path (Join-Path $Backup $p)) {
            Write-Output "$p foi desinstalado neste backup. Reinstalar so pelo site oficial (a pessoa baixa e instala). Dados do programa antigo em: $(Join-Path $Backup $p)"
        }
    }
} catch {
    $falhou = $true
    Write-Output "ERRO: $($_.Exception.Message)"
}

if ($falhou) { Write-Output 'FIM ERRO' } else { Write-Output 'FIM OK' }
Stop-Transcript | Out-Null
