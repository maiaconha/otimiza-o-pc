# FASE 2 (a) - Inicializacao e segundo plano: LEITURA COMO ADMINISTRADOR
# SOMENTE LEITURA. Nao muda registro, tarefas, servicos nem arquivos (so grava o log em C:\OtimizacaoPC\logs).
# Serve para confirmar o que sem elevacao nao da para ler neste PC:
#  1) Tarefas agendadas de terceiros ou com gatilho de logon/boot (Get-ScheduledTask falha aqui e a pasta Tasks da acesso negado sem elevacao).
#  2) Prefetch dos apps citados no relatorio (quantas vezes e quando abriram).
#  3) Configuracao dos servicos de terceiros ligados a apps de usuario.
# Rodar elevado:
#   Start-Process powershell.exe -Verb RunAs -ArgumentList '-NoProfile -ExecutionPolicy Bypass -File "C:\OtimizacaoPC\scripts\fase2_a_leitura_admin.ps1"'

$ErrorActionPreference = 'Stop'
$ts = Get-Date -Format 'yyyyMMdd_HHmmss'
New-Item -ItemType Directory -Force -Path 'C:\OtimizacaoPC\logs' | Out-Null
Start-Transcript -Path "C:\OtimizacaoPC\logs\fase2_a_leitura_admin_$ts.log" -Force | Out-Null

$ok = $false
try {
    $ident = [Security.Principal.WindowsIdentity]::GetCurrent()
    $admin = (New-Object Security.Principal.WindowsPrincipal($ident)).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    Write-Output "Usuario: $($ident.Name) | Elevado: $admin"
    if (-not $admin) { throw 'Este script precisa ser executado como administrador (so leitura).' }

    # ---------- 1) Tarefas agendadas (lendo os XML da pasta Tasks) ----------
    Write-Output ''
    Write-Output '=== 1) Tarefas: de terceiros, ou do Windows com gatilho de logon/boot e executavel fora do Windows ==='
    $raizT = 'C:\Windows\System32\Tasks'
    $arquivos = @(Get-ChildItem -LiteralPath $raizT -Recurse -File -Force -ErrorAction SilentlyContinue)
    Write-Output "Arquivos de tarefa lidos: $($arquivos.Count)"
    $total = 0
    foreach ($f in $arquivos) {
        $rel = $f.FullName.Substring($raizT.Length)
        try { [xml]$x = [IO.File]::ReadAllText($f.FullName) } catch { Write-Output "  (nao deu para ler $rel)"; continue }
        $gatilhos = @()
        if ($x.Task.Triggers) { $gatilhos = @($x.Task.Triggers.ChildNodes | Where-Object { $_.NodeType -eq 'Element' } | ForEach-Object { $_.LocalName }) }
        $execs = @()
        if ($x.Task.Actions) { $execs = @($x.Task.Actions.ChildNodes | Where-Object { $_.LocalName -eq 'Exec' } | ForEach-Object { ("{0} {1}" -f $_.Command, $_.Arguments).Trim() }) }
        $com = @($x.Task.Actions.ChildNodes | Where-Object { $_.LocalName -eq 'ComHandler' }).Count
        $daMicrosoft = $rel -match '^\\Microsoft\\'
        $exeFora = @($execs | Where-Object { $_ -notmatch '(?i)^"?(%windir%|%systemroot%|C:\\Windows\\)' }).Count -gt 0
        $logonBoot = @($gatilhos | Where-Object { $_ -in 'LogonTrigger', 'BootTrigger', 'SessionStateChangeTrigger', 'IdleTrigger' }).Count -gt 0
        if ((-not $daMicrosoft) -or ($exeFora -and $logonBoot)) {
            $total++
            $hab = if ($x.Task.Settings.Enabled -eq 'false') { 'DESATIVADA' } else { 'ativa' }
            $escondida = if ($x.Task.Settings.Hidden -eq 'true') { ' (escondida)' } else { '' }
            Write-Output ("{0} | {1}{2} | autor={3} | gatilhos={4}" -f $rel, $hab, $escondida, $x.Task.RegistrationInfo.Author, ($gatilhos -join ','))
            foreach ($e in $execs) { Write-Output ("    -> {0}" -f $e) }
            if ($com -gt 0) { Write-Output "    -> (ComHandler)" }
        }
    }
    Write-Output "Tarefas listadas: $total (sem elevacao, o schtasks mostrou 13 fora de \Microsoft\)"

    # ---------- 2) Prefetch ----------
    Write-Output ''
    Write-Output '=== 2) Prefetch dos apps citados (ultima execucao = data de gravacao do .pf) ==='
    $pf = 'C:\Windows\Prefetch'
    if (-not (Test-Path -LiteralPath $pf)) { Write-Output 'Pasta Prefetch nao existe.' }
    else {
        $todos = @(Get-ChildItem -LiteralPath $pf -Filter '*.pf' -Force -ErrorAction SilentlyContinue)
        Write-Output "Arquivos .pf no total: $($todos.Count)"
        $todos | Where-Object { $_.Name -match '(?i)^(MEDAL|OPERA|BROWSER_ASSISTANT|SPOTIFY|WHATSAPP|CHATGPT|CODEX|DISCORD|UPDATE\.EXE|MSEDGE|MSEDGEWEBVIEW2|UPC|EPICGAMESLAUNCHER|GOOGLEPLAYGAMES|VGTRAY|STEAM)' } |
            Sort-Object LastWriteTime -Descending |
            ForEach-Object { Write-Output ("{0,-45} ultima={1}  criado={2}" -f $_.Name, $_.LastWriteTime.ToString('yyyy-MM-dd HH:mm'), $_.CreationTime.ToString('yyyy-MM-dd HH:mm')) }
    }

    # ---------- 3) Servicos de terceiros ligados a apps de usuario ----------
    Write-Output ''
    Write-Output '=== 3) Servicos (registro, so leitura) ==='
    $tipos = @{ 0 = 'Boot'; 1 = 'Sistema'; 2 = 'Automatico'; 3 = 'Manual'; 4 = 'Desativado' }
    $base = 'HKLM:\SYSTEM\CurrentControlSet\Services'
    $padrao = '(?i)^(GooglePlayGames|LDPlayer|Steam Client Service|EpicGamesUpdater|EpicOnlineServices|UpcElevationService|CodexSandboxService|vgc$|vgk$|edgeupdate|GoogleUpdater|MicrosoftEdgeElevationService)'
    Get-ChildItem -LiteralPath $base | Where-Object { $_.PSChildName -match $padrao } | ForEach-Object {
        $p = Get-ItemProperty -LiteralPath $_.PSPath
        $ini = if ($null -ne $p.Start) { $tipos[[int]$p.Start] } else { '?' }
        $atr = if ($p.DelayedAutostart -eq 1) { ' (atrasado)' } else { '' }
        $img = "$($p.ImagePath)"
        $exe = $img.Trim()
        if ($exe.StartsWith('"')) { $exe = $exe.Substring(1, $exe.IndexOf('"', 1) - 1) } elseif ($exe -match '^(\S+\.(exe|sys))') { $exe = $matches[1] }
        $exe = [Environment]::ExpandEnvironmentVariables(($exe -replace '^\\SystemRoot', '%SystemRoot%' -replace '^System32', '%SystemRoot%\System32'))
        $existe = if ($exe) { Test-Path -LiteralPath $exe } else { $false }
        Write-Output ("{0,-42} inicio={1}{2} | exe existe={3} | {4}" -f $_.PSChildName, $ini, $atr, $existe, $img)
    }

    $ok = $true
} catch {
    Write-Output "ERRO: $($_.Exception.Message)"
} finally {
    if ($ok) { Write-Output 'FIM OK' } else { Write-Output 'FIM ERRO' }
    Stop-Transcript | Out-Null
}
