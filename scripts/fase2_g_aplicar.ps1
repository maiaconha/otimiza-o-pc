# fase2_g_aplicar.ps1
# Frente (g) - Configuracoes do Windows. Aplica SO registros/politicas aprovados:
#   Padrao (desempenho): Modo de Jogo ligado; gravacao de jogos (GameDVR) desligada, incluindo a politica AllowGameDVR.
#   -IncluirPrivacidade: dicas/sugestoes, recomendacoes do Iniciar, ID de publicidade, destaques da pesquisa,
#                        Widgets (so confere), Copilot, Recall/Click to Do, Otimizacao de Entrega so por HTTP.
#   -PularModoDeJogo: nao mexe no Modo de Jogo (para medi-lo separado no benchmark).
#   -DryRun: so mostra o que faria; nao grava nada nem faz backup.
# NAO inclui plano de energia, servicos, remocao de apps, telemetria nem Hyper-V.
# Antes de gravar: reg export de cada chave em C:\OtimizacaoPC\backups\g\<data>\ e estado_antes.json (usado pelo fase2_g_reverter.ps1).
# Como rodar (a pessoa clica "Sim" no UAC):
#   Start-Process powershell.exe -Verb RunAs -ArgumentList '-NoProfile -ExecutionPolicy Bypass -File "C:\OtimizacaoPC\scripts\fase2_g_aplicar.ps1" -DryRun'
param(
    [switch]$DryRun,
    [switch]$PularModoDeJogo,
    [switch]$IncluirPrivacidade
)

$ErrorActionPreference = 'Stop'
$ts  = Get-Date -Format 'yyyyMMdd_HHmmss'
$log = "C:\OtimizacaoPC\logs\fase2_g_aplicar_$ts.log"
Start-Transcript -Path $log -Force | Out-Null
$ok = $true

function Abrir-Base([string]$hive) {
    if ($hive -eq 'HKCU') { $h = [Microsoft.Win32.RegistryHive]::CurrentUser } else { $h = [Microsoft.Win32.RegistryHive]::LocalMachine }
    return [Microsoft.Win32.RegistryKey]::OpenBaseKey($h, [Microsoft.Win32.RegistryView]::Registry64)
}

function Ler-Valor([string]$hive, [string]$sub, [string]$nome) {
    $base = Abrir-Base $hive
    try {
        $k = $base.OpenSubKey($sub, $false)
        if ($null -eq $k) { return [pscustomobject]@{ KeyExisted = $false; ValueExisted = $false; Kind = $null; Value = $null } }
        try {
            if ($k.GetValueNames() -contains $nome) {
                $kind = $k.GetValueKind($nome).ToString()
                $v = $k.GetValue($nome, $null, [Microsoft.Win32.RegistryValueOptions]::DoNotExpandEnvironmentNames)
                return [pscustomobject]@{ KeyExisted = $true; ValueExisted = $true; Kind = $kind; Value = $v }
            }
            return [pscustomobject]@{ KeyExisted = $true; ValueExisted = $false; Kind = $null; Value = $null }
        } finally { $k.Close() }
    } finally { $base.Close() }
}

function Gravar-Dword([string]$hive, [string]$sub, [string]$nome, [int]$valor) {
    $base = Abrir-Base $hive
    try {
        $k = $base.CreateSubKey($sub)
        try { $k.SetValue($nome, $valor, [Microsoft.Win32.RegistryValueKind]::DWord) } finally { $k.Close() }
    } finally { $base.Close() }
}

try {
    Write-Output "fase2_g_aplicar.ps1 | DryRun=$DryRun | PularModoDeJogo=$PularModoDeJogo | IncluirPrivacidade=$IncluirPrivacidade"
    Write-Output 'Lembrete: o ponto de restauracao deve ser criado antes da aplicacao (FASE 4).'

    # 1) Administrador (obrigatorio para gravar; as politicas ficam em HKLM)
    $id = [Security.Principal.WindowsIdentity]::GetCurrent()
    $isAdmin = (New-Object Security.Principal.WindowsPrincipal($id)).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    Write-Output "Usuario: $($id.Name) | Administrador: $isAdmin"
    if (-not $DryRun -and -not $isAdmin) { throw 'Para gravar, rode como administrador (veja o cabecalho). Nada foi alterado.' }

    # 2) Fora de pacote MSIX (senao o HKCU seria uma copia virtual)
    if (-not ('ChkPkgG.Pkg' -as [type])) {
        Add-Type -Namespace ChkPkgG -Name Pkg -MemberDefinition @'
[DllImport("kernel32.dll", CharSet = CharSet.Unicode)]
public static extern int GetCurrentPackageFullName(ref int packageFullNameLength, System.Text.StringBuilder packageFullName);
'@
    }
    $len = 0
    $rc = [ChkPkgG.Pkg]::GetCurrentPackageFullName([ref]$len, $null)
    Write-Output "GetCurrentPackageFullName = $rc (15700 = fora de pacote)"
    if ($rc -ne 15700) { throw 'Este PowerShell esta dentro de um pacote MSIX: o HKCU seria uma copia virtual. Abortado antes de gravar.' }

    # 3) O PowerShell elevado precisa ser do mesmo usuario que esta logado (senao o HKCU seria de outra conta)
    if ($isAdmin) {
        $donos = @(Get-Process -Name explorer -IncludeUserName -ErrorAction SilentlyContinue | Where-Object { $_.UserName } | ForEach-Object { $_.UserName } | Select-Object -Unique)
        if ($donos.Count -gt 0) {
            Write-Output "Sessao(oes) aberta(s) (explorer): $($donos -join ', ')"
            if ($donos -notcontains $id.Name) { throw "PowerShell elevado como $($id.Name), mas a sessao aberta e de $($donos -join ', '). O HKCU seria o errado. Abortado." }
        } else { Write-Output 'Aviso: nao consegui ler o dono do explorer.exe; conferir no log se o usuario acima e o da pessoa.' }
    } else { Write-Output 'DryRun sem administrador: conferencia do usuario e itens HKLM so leitura.' }

    # 4) Lista de itens
    $itens = New-Object System.Collections.Generic.List[object]
    function Novo-Item([string]$grupo, [string]$hive, [string]$sub, [string]$nome, [int]$valor, [string]$desc) {
        $itens.Add([pscustomobject]@{ Grupo = $grupo; Hive = $hive; SubKey = $sub; Name = $nome; NewValue = $valor; Desc = $desc })
    }
    if (-not $PularModoDeJogo) {
        Novo-Item 'jogo' 'HKCU' 'Software\Microsoft\GameBar' 'AutoGameModeEnabled' 1 'Modo de Jogo ligado'
        Novo-Item 'jogo' 'HKCU' 'Software\Microsoft\GameBar' 'AllowAutoGameMode' 1 'Modo de Jogo permitido'
    }
    Novo-Item 'jogo' 'HKCU' 'System\GameConfigStore' 'GameDVR_Enabled' 0 'Gravacao de jogos desligada'
    Novo-Item 'jogo' 'HKCU' 'Software\Microsoft\Windows\CurrentVersion\GameDVR' 'AppCaptureEnabled' 0 'Captura de jogos desligada'
    Novo-Item 'jogo' 'HKCU' 'Software\Microsoft\Windows\CurrentVersion\GameDVR' 'HistoricalCaptureEnabled' 0 'Gravar em segundo plano desligado'
    Novo-Item 'jogo' 'HKLM' 'SOFTWARE\Policies\Microsoft\Windows\GameDVR' 'AllowGameDVR' 0 'Politica: gravacao e transmissao de jogos desligadas'
    if ($IncluirPrivacidade) {
        Novo-Item 'privacidade' 'HKCU' 'Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager' 'SubscribedContent-338389Enabled' 0 'Dicas e sugestoes nas notificacoes'
        Novo-Item 'privacidade' 'HKCU' 'Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' 'Start_IrisRecommendations' 0 'Recomendacoes (dicas/promocoes) no Iniciar'
        Novo-Item 'privacidade' 'HKCU' 'Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' 'Start_AccountNotifications' 0 'Notificacoes de conta no Iniciar'
        Novo-Item 'privacidade' 'HKLM' 'SOFTWARE\Policies\Microsoft\Windows\AdvertisingInfo' 'DisabledByGroupPolicy' 1 'Politica: ID de publicidade desligado'
        Novo-Item 'privacidade' 'HKLM' 'SOFTWARE\Policies\Microsoft\Windows\Windows Search' 'EnableDynamicContentInWSB' 0 'Politica: destaques da pesquisa desligados'
        Novo-Item 'privacidade' 'HKLM' 'SOFTWARE\Policies\Microsoft\Dsh' 'AllowNewsAndInterests' 0 'Politica: Widgets desligados (ja deve estar)'
        Novo-Item 'privacidade' 'HKCU' 'Software\Policies\Microsoft\Windows\WindowsCopilot' 'TurnOffWindowsCopilot' 1 'Politica: Copilot desligado'
        Novo-Item 'privacidade' 'HKCU' 'Software\Policies\Microsoft\Windows\WindowsAI' 'DisableAIDataAnalysis' 1 'Politica: Recall sem snapshots (usuario)'
        Novo-Item 'privacidade' 'HKLM' 'SOFTWARE\Policies\Microsoft\Windows\WindowsAI' 'DisableAIDataAnalysis' 1 'Politica: Recall sem snapshots (computador)'
        Novo-Item 'privacidade' 'HKCU' 'Software\Policies\Microsoft\Windows\WindowsAI' 'DisableClickToDo' 1 'Politica: Click to Do desligado'
        Novo-Item 'privacidade' 'HKLM' 'SOFTWARE\Policies\Microsoft\Windows\DeliveryOptimization' 'DODownloadMode' 0 'Politica: Otimizacao de Entrega so HTTP (sem enviar a outros PCs)'
    }

    # 5) Estado atual de tudo (lido ANTES de qualquer gravacao)
    $estado = New-Object System.Collections.Generic.List[object]
    foreach ($it in $itens) {
        $cur = Ler-Valor $it.Hive $it.SubKey $it.Name
        $muda = -not ($cur.ValueExisted -and $cur.Kind -eq 'DWord' -and [int64]$cur.Value -eq [int64]$it.NewValue)
        $estado.Add([pscustomobject]@{
            Grupo = $it.Grupo; Hive = $it.Hive; SubKey = $it.SubKey; Name = $it.Name; Desc = $it.Desc
            KeyExisted = $cur.KeyExisted; ValueExisted = $cur.ValueExisted; OldKind = $cur.Kind; OldValue = $cur.Value
            NewValue = $it.NewValue; Changed = $muda
        })
        if ($cur.ValueExisted) { $antes = "$($cur.Value) ($($cur.Kind))" } elseif ($cur.KeyExisted) { $antes = '(valor nao existe)' } else { $antes = '(chave nao existe)' }
        if ($muda) { $acao = 'GRAVAR' } else { $acao = 'ja esta certo' }
        Write-Output ("[{0}] {1}\{2} | {3}: {4} -> {5} | {6} | {7}" -f $it.Grupo, $it.Hive, $it.SubKey, $it.Name, $antes, $it.NewValue, $acao, $it.Desc)
    }
    $aMudar = @($estado | Where-Object { $_.Changed })
    Write-Output "Itens: $($estado.Count) | a gravar: $($aMudar.Count)"

    if ($DryRun) {
        Write-Output 'DryRun: nada foi gravado e nenhum backup foi feito.'
    } elseif ($aMudar.Count -eq 0) {
        Write-Output 'Nada a fazer: tudo ja esta no valor desejado.'
    } else {
        # 6) Backup: reg export de cada chave existente + estado_antes.json
        $bk = "C:\OtimizacaoPC\backups\g\$ts"
        New-Item -ItemType Directory -Path $bk -Force | Out-Null
        $chaves = @($aMudar | ForEach-Object { "$($_.Hive)\$($_.SubKey)" } | Select-Object -Unique)
        $n = 0
        foreach ($c in $chaves) {
            $n++
            $partes = $c.Split('\', 2)
            $ex = Ler-Valor $partes[0] $partes[1] '__nao_existe__'
            if ($ex.KeyExisted) {
                $arq = Join-Path $bk ("{0:D2}_{1}.reg" -f $n, (($c -replace '[\\ ]', '_')))
                & reg.exe export $c $arq /y /reg:64 | Out-Null
                if ($LASTEXITCODE -ne 0) { throw "reg export falhou para $c (codigo $LASTEXITCODE). Nada foi gravado." }
                Write-Output "Backup: $c -> $arq"
            } else {
                Write-Output "Backup: $c nao existe (sera criada; o reverter apaga se ficar vazia)"
            }
        }
        $manif = Join-Path $bk 'estado_antes.json'
        $json = ConvertTo-Json -InputObject $estado.ToArray() -Depth 4
        [System.IO.File]::WriteAllText($manif, $json, (New-Object System.Text.UTF8Encoding($true)))
        Write-Output "Estado anterior salvo em: $manif"

        # 7) Gravar
        foreach ($e in $aMudar) {
            Gravar-Dword $e.Hive $e.SubKey $e.Name $e.NewValue
            Write-Output ("Gravado: {0}\{1} | {2} = {3}" -f $e.Hive, $e.SubKey, $e.Name, $e.NewValue)
        }

        # 8) Conferir
        $falhas = 0
        foreach ($e in $estado) {
            $v = Ler-Valor $e.Hive $e.SubKey $e.Name
            if (-not ($v.ValueExisted -and $v.Kind -eq 'DWord' -and [int64]$v.Value -eq [int64]$e.NewValue)) {
                $falhas++
                Write-Output ("CONFERENCIA FALHOU: {0}\{1} | {2} = {3}" -f $e.Hive, $e.SubKey, $e.Name, $v.Value)
            }
        }
        if ($falhas -gt 0) { throw "$falhas item(ns) nao ficaram com o valor esperado. Para desfazer: fase2_g_reverter.ps1 -Manifesto `"$manif`"" }
        Write-Output 'Conferencia: todos os itens com o valor esperado.'
        Write-Output 'Proximo passo: sair da conta e entrar de novo (ou reiniciar) para tudo valer.'
        Write-Output "Para desfazer: fase2_g_reverter.ps1 -Manifesto `"$manif`""
    }
}
catch {
    $ok = $false
    Write-Output ("ERRO: " + $_.Exception.Message)
}
finally {
    if ($ok) { Write-Output 'FIM OK' } else { Write-Output 'FIM ERRO' }
    Stop-Transcript | Out-Null
}
