# FASE 2 (a) - Inicializacao e segundo plano: APLICAR
# Desliga entradas de inicializacao do mesmo jeito que o Gerenciador de Tarefas (StartupApproved),
# sem apagar chaves, atalhos ou arquivos. Faz backup antes. Efeito no proximo logon; nao fecha programas abertos.
#
# Uso (primeiro sempre com -DryRun):
#   powershell -NoProfile -ExecutionPolicy Bypass -File C:\OtimizacaoPC\scripts\fase2_a_aplicar.ps1 -DryRun
#   powershell -NoProfile -ExecutionPolicy Bypass -File C:\OtimizacaoPC\scripts\fase2_a_aplicar.ps1 -Itens "Spotify,ChatGPT"
# Itens padrao: WhatsApp, Spotify, ChatGPT, EdgeAutoLaunch, OperaGX, OperaAssistente, Medal, UbisoftTarefa
# Item opcional (so se pedido): GooglePlayGames
# UbisoftTarefa e GooglePlayGames precisam de administrador; sem elevacao eles sao pulados com aviso.
# Reverter: C:\OtimizacaoPC\scripts\fase2_a_reverter.ps1
param(
    [switch]$DryRun,
    [string[]]$Itens = @('WhatsApp','Spotify','ChatGPT','EdgeAutoLaunch','OperaGX','OperaAssistente','Medal','UbisoftTarefa')
)

$ErrorActionPreference = 'Stop'
$Raiz = 'C:\OtimizacaoPC'
$UsuarioEsperado = 'Admin'
$ts = Get-Date -Format 'yyyyMMdd_HHmmss'
$modo = if ($DryRun) { 'DRYRUN' } else { 'APLICAR' }
New-Item -ItemType Directory -Force -Path "$Raiz\logs" | Out-Null
Start-Transcript -Path "$Raiz\logs\fase2_a_aplicar_${modo}_$ts.log" -Force | Out-Null

$ok = $false
try {
    $validos = @('WhatsApp','Spotify','ChatGPT','EdgeAutoLaunch','OperaGX','OperaAssistente','Medal','UbisoftTarefa','GooglePlayGames')
    $Itens = @($Itens | ForEach-Object { $_ -split ',' } | ForEach-Object { $_.Trim() } | Where-Object { $_ })
    foreach ($i in $Itens) { if ($validos -notcontains $i) { throw "Item desconhecido: '$i'. Validos: $($validos -join ', ')" } }
    Write-Output "Modo: $modo"
    Write-Output "Itens pedidos: $($Itens -join ', ')"

    # ---------- Conferencias de seguranca (antes de qualquer gravacao) ----------
    Add-Type -Namespace OtimPC -Name Pkg -MemberDefinition '[DllImport("kernel32.dll", CharSet=CharSet.Unicode)] public static extern int GetCurrentPackageFullName(ref int packageFullNameLength, System.Text.StringBuilder packageFullName);'
    $len = 0
    $rc = [OtimPC.Pkg]::GetCurrentPackageFullName([ref]$len, $null)
    Write-Output "GetCurrentPackageFullName = $rc"
    if ($rc -ne 15700) { throw "Este PowerShell esta dentro de um pacote MSIX (codigo $rc). O HKCU seria uma copia virtual. Abortado antes de gravar." }
    $ident = [Security.Principal.WindowsIdentity]::GetCurrent()
    $usuario = $ident.Name.Split('\')[-1]
    if ($usuario -ne $UsuarioEsperado) { throw "Usuario atual '$($ident.Name)' nao e '$UsuarioEsperado'. O HKCU seria de outra conta. Abortado." }
    $admin = (New-Object Security.Principal.WindowsPrincipal($ident)).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    Write-Output "Usuario: $($ident.Name) | Elevado: $admin"

    # ---------- Funcoes ----------
    function ParaHex($b) { if ($null -eq $b) { return $null }; return (($b | ForEach-Object { ([byte]$_).ToString('X2') }) -join ' ') }
    function BytesDesligado {
        $b = New-Object byte[] 12
        $b[0] = 3
        $ft = [BitConverter]::GetBytes((Get-Date).ToFileTimeUtc())
        [Array]::Copy($ft, 0, $b, 4, 8)
        return ,$b
    }
    function LerValor([string]$chave, [string]$nome) {
        if (-not (Test-Path -LiteralPath $chave)) { return $null }
        $it = Get-Item -LiteralPath $chave
        if ($it.GetValueNames() -notcontains $nome) { return $null }
        return ,($it.GetValue($nome))
    }

    $kRun  = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run'
    $kSA   = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run'
    $kSAF  = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\StartupFolder'
    $kApps = 'HKCU:\Software\Classes\Local Settings\Software\Microsoft\Windows\CurrentVersion\AppModel\SystemAppData'
    $pastaIni = [Environment]::GetFolderPath('Startup')
    $tarefaUbi = '\Ubisoft\Ubisoft Connect Background Update'

    $acoes = New-Object System.Collections.Generic.List[object]

    # ---------- Planejamento: entradas Run do HKCU (StartupApproved\Run) ----------
    $mapaRun = [ordered]@{
        'Spotify'         = '^Spotify$'
        'OperaGX'         = '^Opera GX Stable$'
        'OperaAssistente' = '^Opera GX Browser Assistant$'
        'Medal'           = '^Medal$'
        'EdgeAutoLaunch'  = '^MicrosoftEdgeAutoLaunch_'
    }
    $nomesRun = @((Get-Item -LiteralPath $kRun).GetValueNames())
    foreach ($item in $mapaRun.Keys) {
        if ($Itens -notcontains $item) { continue }
        $achados = @($nomesRun | Where-Object { $_ -match $mapaRun[$item] })
        if ($achados.Count -eq 0) { Write-Output "[$item] entrada Run nao encontrada; nada a fazer."; continue }
        foreach ($nome in $achados) {
            $orig = LerValor $kSA $nome
            if ($null -ne $orig -and $orig.Length -ge 1 -and (([byte]$orig[0]) -band 1) -eq 1) { Write-Output "[$item] '$nome' ja esta desligado; nada a fazer."; continue }
            $acoes.Add([pscustomobject]@{ Item = $item; Tipo = 'StartupApproved'; Chave = $kSA; Nome = $nome; Original = (ParaHex $orig); Descricao = "Desligar '$nome' no logon (StartupApproved\Run = 03)" })
        }
    }

    # ---------- ChatGPT: atalho na pasta Inicializar (StartupApproved\StartupFolder) ----------
    if ($Itens -contains 'ChatGPT') {
        $lnk = Join-Path $pastaIni 'ChatGPT.lnk'
        if (-not (Test-Path -LiteralPath $lnk)) { Write-Output "[ChatGPT] atalho $lnk nao existe; nada a fazer." }
        else {
            $orig = LerValor $kSAF 'ChatGPT.lnk'
            if ($null -ne $orig -and $orig.Length -ge 1 -and (([byte]$orig[0]) -band 1) -eq 1) { Write-Output "[ChatGPT] ja esta desligado; nada a fazer." }
            else { $acoes.Add([pscustomobject]@{ Item = 'ChatGPT'; Tipo = 'StartupApproved'; Chave = $kSAF; Nome = 'ChatGPT.lnk'; Original = (ParaHex $orig); Descricao = "Desligar o atalho ChatGPT.lnk da pasta Inicializar (StartupApproved\StartupFolder = 03; o atalho nao e apagado)" }) }
        }
    }

    # ---------- WhatsApp: tarefa de inicializacao do app da Store ----------
    if ($Itens -contains 'WhatsApp') {
        $pk = @(Get-ChildItem -LiteralPath $kApps -ErrorAction SilentlyContinue | Where-Object { $_.PSChildName -like '5319275A.51895FA4EA97F_*' })
        $achou = $false
        foreach ($p in $pk) {
            foreach ($sub in @(Get-ChildItem -LiteralPath $p.PSPath -ErrorAction SilentlyContinue)) {
                $it = Get-Item -LiteralPath $sub.PSPath
                if ($it.GetValueNames() -notcontains 'State') { continue }
                $achou = $true
                $st = [int]$it.GetValue('State')
                $chave = 'HKCU:\' + ($sub.Name -replace '^HKEY_CURRENT_USER\\', '')
                if ($st -eq 2) { $acoes.Add([pscustomobject]@{ Item = 'WhatsApp'; Tipo = 'AppStartupTask'; Chave = $chave; Nome = 'State'; Original = $st; Descricao = "Desligar a inicializacao do WhatsApp (State 2 -> 1, igual a Configuracoes > Aplicativos > Inicializacao)" }) }
                elseif ($st -eq 4) { Write-Output "[WhatsApp] ligado por politica (State=4); o script nao muda isso." }
                else { Write-Output "[WhatsApp] ja desligado (State=$st); nada a fazer." }
            }
        }
        if (-not $achou) { Write-Output "[WhatsApp] tarefa de inicializacao nao encontrada; nada a fazer." }
    }

    # ---------- Ubisoft: tarefa diaria (admin) ----------
    if ($Itens -contains 'UbisoftTarefa') {
        # cmd /c com 2>nul: no PowerShell 5.1, redirecionar o stderr de um exe com ErrorActionPreference=Stop vira erro.
        $xmlTxt = (& cmd.exe /c "schtasks.exe /query /tn `"$tarefaUbi`" /xml 2>nul") -join "`r`n"
        if ($LASTEXITCODE -ne 0 -or -not $xmlTxt) { Write-Output "[UbisoftTarefa] tarefa nao encontrada; nada a fazer." }
        else {
            [xml]$doc = ($xmlTxt -replace '^\s*<\?xml[^>]*\?>', '')
            $hab = $true
            if ($doc.Task.Settings.Enabled -eq 'false') { $hab = $false }
            if (-not $hab) { Write-Output "[UbisoftTarefa] ja desativada; nada a fazer." }
            elseif (-not $admin) { Write-Output "[UbisoftTarefa] PULADO: precisa rodar como administrador." }
            else { $acoes.Add([pscustomobject]@{ Item = 'UbisoftTarefa'; Tipo = 'Tarefa'; Chave = $tarefaUbi; Nome = $tarefaUbi; Original = 'Habilitada'; Descricao = "Desativar a tarefa '$tarefaUbi' (diaria as 21:55); nao apaga" }) }
        }
    }

    # ---------- Google Play Games Services: automatico -> manual (admin, opcional) ----------
    if ($Itens -contains 'GooglePlayGames') {
        $svcs = @(Get-CimInstance Win32_Service -Filter "Name LIKE 'GooglePlayGamesServices%'" -Property Name, StartMode, DelayedAutoStart)
        if ($svcs.Count -eq 0) { Write-Output "[GooglePlayGames] servico nao encontrado; nada a fazer." }
        foreach ($s in $svcs) {
            if ($s.StartMode -ne 'Auto') { Write-Output "[GooglePlayGames] $($s.Name) ja esta '$($s.StartMode)'; nada a fazer."; continue }
            if (-not $admin) { Write-Output "[GooglePlayGames] PULADO: precisa rodar como administrador."; continue }
            $origModo = if ($s.DelayedAutoStart) { 'delayed-auto' } else { 'auto' }
            $acoes.Add([pscustomobject]@{ Item = 'GooglePlayGames'; Tipo = 'Servico'; Chave = $s.Name; Nome = $s.Name; Original = $origModo; Descricao = "Servico '$($s.Name)': automatico -> manual (nao para o servico agora; nao apaga)" })
        }
    }

    Write-Output ''
    Write-Output "=== Mudancas planejadas: $($acoes.Count) ==="
    foreach ($a in $acoes) { Write-Output (" - [{0}] {1}" -f $a.Item, $a.Descricao) }

    if ($acoes.Count -eq 0) { Write-Output 'Nada a mudar.'; $ok = $true; return }
    if ($DryRun) { Write-Output ''; Write-Output 'DryRun: nada foi gravado e nenhum backup foi criado.'; $ok = $true; return }

    # ---------- Backup (tem que dar certo antes de mudar qualquer coisa) ----------
    $bk = "$Raiz\backups\a\$ts"
    New-Item -ItemType Directory -Force -Path $bk | Out-Null
    function Exportar([string]$regPath, [string]$arquivo) {
        & reg.exe export $regPath $arquivo /y | Out-Null
        if ($LASTEXITCODE -ne 0) { throw "Falha no reg export de $regPath" }
        Write-Output "Backup: $arquivo"
    }
    Exportar 'HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved' "$bk\HKCU_StartupApproved.reg"
    Exportar 'HKCU\Software\Microsoft\Windows\CurrentVersion\Run' "$bk\HKCU_Run.reg"
    $i = 0
    foreach ($a in @($acoes | Where-Object { $_.Tipo -eq 'AppStartupTask' })) {
        $i++
        Exportar ($a.Chave -replace '^HKCU:\\', 'HKCU\') "$bk\HKCU_AppStartupTask_$i.reg"
    }
    foreach ($a in @($acoes | Where-Object { $_.Tipo -eq 'Tarefa' })) {
        $x = (& schtasks.exe /query /tn $a.Nome /xml) -join "`r`n"
        if ($LASTEXITCODE -ne 0) { throw "Falha ao exportar a tarefa $($a.Nome)" }
        [IO.File]::WriteAllText("$bk\Tarefa_Ubisoft.xml", $x, (New-Object Text.UnicodeEncoding($false, $true)))
        Write-Output "Backup: $bk\Tarefa_Ubisoft.xml"
    }
    foreach ($a in @($acoes | Where-Object { $_.Tipo -eq 'Servico' })) {
        (& sc.exe qc $a.Nome) | Out-File -FilePath "$bk\Servico_$($a.Nome).txt" -Encoding utf8
        Write-Output "Backup: $bk\Servico_$($a.Nome).txt"
    }
    $estado = [pscustomobject]@{ Criado = (Get-Date).ToString('s'); Usuario = $ident.Name; Acoes = $acoes.ToArray() }
    $estado | ConvertTo-Json -Depth 5 | Out-File -FilePath "$bk\estado_antes.json" -Encoding utf8
    Set-Content -LiteralPath "$Raiz\backups\a\ultimo.txt" -Value $bk -Encoding UTF8
    Write-Output "Backup completo em $bk"

    # ---------- Aplicar ----------
    $falhas = 0
    foreach ($a in $acoes) {
        try {
            switch ($a.Tipo) {
                'StartupApproved' {
                    if (-not (Test-Path -LiteralPath $a.Chave)) { New-Item -Path $a.Chave -Force | Out-Null }
                    New-ItemProperty -LiteralPath $a.Chave -Name $a.Nome -Value (BytesDesligado) -PropertyType Binary -Force | Out-Null
                }
                'AppStartupTask' {
                    New-ItemProperty -LiteralPath $a.Chave -Name 'State' -Value 1 -PropertyType DWord -Force | Out-Null
                }
                'Tarefa' {
                    & schtasks.exe /change /tn $a.Nome /disable | Out-Null
                    if ($LASTEXITCODE -ne 0) { throw "schtasks /change retornou $LASTEXITCODE" }
                }
                'Servico' {
                    & sc.exe config $a.Nome start= demand | Out-Null
                    if ($LASTEXITCODE -ne 0) { throw "sc config retornou $LASTEXITCODE" }
                }
            }
            Write-Output ("OK   [{0}] {1}" -f $a.Item, $a.Descricao)
        } catch {
            $falhas++
            Write-Output ("FALHA [{0}] {1}: {2}" -f $a.Item, $a.Descricao, $_.Exception.Message)
        }
    }

    # ---------- Conferencia ----------
    Write-Output ''
    Write-Output '=== Conferencia depois de aplicar ==='
    foreach ($a in $acoes) {
        switch ($a.Tipo) {
            'StartupApproved' { $v = LerValor $a.Chave $a.Nome; Write-Output ("[{0}] {1} = {2}" -f $a.Item, $a.Nome, (ParaHex $v)) }
            'AppStartupTask'  { Write-Output ("[{0}] State = {1}" -f $a.Item, (Get-ItemProperty -LiteralPath $a.Chave -Name State).State) }
            'Tarefa'          { $x = [xml]((((& schtasks.exe /query /tn $a.Nome /xml) -join "`r`n")) -replace '^\s*<\?xml[^>]*\?>', ''); Write-Output ("[{0}] Enabled = {1}" -f $a.Item, $x.Task.Settings.Enabled) }
            'Servico'         { Write-Output ("[{0}] {1}" -f $a.Item, ((& sc.exe qc $a.Nome) | Where-Object { $_ -match 'START_TYPE' })) }
        }
    }
    Write-Output ''
    Write-Output 'Efeito: no proximo logon. Os programas que ja estao abertos continuam ate serem fechados ou ate reiniciar.'
    Write-Output "Para desfazer: powershell -NoProfile -ExecutionPolicy Bypass -File $Raiz\scripts\fase2_a_reverter.ps1"
    if ($falhas -gt 0) { throw "$falhas mudanca(s) falharam. Veja as linhas FALHA acima." }
    $ok = $true
} catch {
    Write-Output "ERRO: $($_.Exception.Message)"
} finally {
    if ($ok) { Write-Output 'FIM OK' } else { Write-Output 'FIM ERRO' }
    Stop-Transcript | Out-Null
}
