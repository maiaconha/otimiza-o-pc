# FASE 4 - script unico de aplicacao. A PESSOA roda este comando (Win+R ou terminal):
#   powershell -NoProfile -ExecutionPolicy Bypass -File C:\OtimizacaoPC\scripts\fase4_aplicar.ps1
# Ele pede o UAC uma vez e faz, nesta ordem:
#   1. Simulacao (-DryRun) de todas as partes, mostrando o que vai mudar.
#   2. Espera a pessoa digitar APLICAR.
#   3. Repara no WMI o registro da Restauracao do Sistema e da compressao de memoria (mofcomp dos arquivos originais do Windows).
#   4. Liga a Restauracao do Sistema no C: (limite de 6 GB) e cria o ponto de restauracao. Se falhar, PARA.
#   5. Aplica: Windows (Modo de Jogo, gravacao), inicializacao, memoria/energia/TRIM, restos de software, Urban VPN, servico orfao, limpeza para a Lixeira.
#   6. Mostra o resumo. Depois: reiniciar o PC.
# Desfazer tudo: fase4_reverter.ps1 (ou a Restauracao do Sistema com o ponto criado aqui).
param([switch]$SoSimular)

$raiz = 'C:\OtimizacaoPC'
$s = "$raiz\scripts"

# ---------- elevacao ----------
$id = [Security.Principal.WindowsIdentity]::GetCurrent()
$admin = (New-Object Security.Principal.WindowsPrincipal $id).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $admin) {
    $extra = if ($SoSimular) { ' -SoSimular' } else { '' }
    Start-Process powershell.exe -Verb RunAs -ArgumentList "-NoProfile -ExecutionPolicy Bypass -NoExit -File `"$PSCommandPath`"$extra"
    return
}

$ts = Get-Date -Format 'yyyyMMdd_HHmmss'
Start-Transcript -Path "$raiz\logs\fase4_aplicar_$ts.log" -Force | Out-Null
$inicio = Get-Date
$resultado = [ordered]@{}
$ok = $false

function Titulo([string]$t) { ''; ('=' * 70); "  $t"; ('=' * 70) }

# Roda uma parte como processo filho e confere o FIM OK no log dela.
function Parte([string]$nome, [string]$padraoLog, [string]$arquivo, [string]$argumentos) {
    Titulo $nome
    $t0 = Get-Date
    $linha = "-NoProfile -ExecutionPolicy Bypass -File `"$s\$arquivo`" $argumentos"
    $p = Start-Process -FilePath powershell.exe -ArgumentList $linha -NoNewWindow -Wait -PassThru
    Start-Sleep -Milliseconds 500
    $log = Get-ChildItem "$raiz\logs" -File | Where-Object { $_.Name -match $padraoLog -and $_.LastWriteTime -ge $t0.AddSeconds(-2) } | Sort-Object LastWriteTime -Descending | Select-Object -First 1
    $fimOk = $false
    if ($log) { $fimOk = ((Get-Content $log.FullName -Raw) -cmatch 'FIM OK') }
    $script:resultado[$nome] = $(if ($fimOk) { "OK ($($log.Name))" } elseif ($log) { "COM PROBLEMA ($($log.Name))" } else { 'SEM LOG' })
    ">>> $nome -> $($script:resultado[$nome])"
    return $fimOk
}

function ClasseExiste([string]$ns, [string]$classe) {
    try { Get-CimClass -Namespace $ns -ClassName $classe -ErrorAction Stop | Out-Null; return $true } catch { return $false }
}

try {
    Titulo 'FASE 4 - conferencias'
    "Usuario: $($id.Name) | Administrador: $admin"
    Add-Type -Namespace OtimF4 -Name Pkg -MemberDefinition '[DllImport("kernel32.dll", CharSet=CharSet.Unicode)] public static extern int GetCurrentPackageFullName(ref int len, System.Text.StringBuilder name);'
    $len = 0; $rc = [OtimF4.Pkg]::GetCurrentPackageFullName([ref]$len, $null)
    "GetCurrentPackageFullName = $rc"
    if ($rc -ne 15700) { throw 'Este PowerShell esta dentro de um pacote de app: o HKCU seria uma copia. Rode pelo Win+R.' }
    $donos = @(Get-Process explorer -IncludeUserName -ErrorAction SilentlyContinue | ForEach-Object UserName | Select-Object -Unique)
    "Sessao aberta: $($donos -join ', ')"
    if ($donos.Count -gt 0 -and $donos -notcontains $id.Name) { throw "O UAC foi aprovado com outra conta ($($id.Name)). O HKCU seria o errado." }
    $livre = [math]::Round((New-Object IO.DriveInfo('C')).AvailableFreeSpace / 1GB, 1)
    "Livre em C: $livre GB"
    if ($livre -lt 3) { throw 'Menos de 3 GB livres no C:. Nao da para criar o ponto de restauracao com seguranca.' }

    $abertos = @(Get-Process -Name 'opera', 'Spotify', 'Discord', 'ChatGPT', 'codex', 'WhatsApp.Root', 'EpicGamesLauncher', 'upc', 'UbisoftConnect', 'RobloxPlayerBeta', 'FortniteClient-Win64-Shipping', 'Medal' -ErrorAction SilentlyContinue | ForEach-Object Name | Select-Object -Unique)
    if ($abertos) { "Aviso: ainda abertos: $($abertos -join ', '). Feche-os (o Claude pode ficar aberto). A limpeza pula o que estiver aberto." }

    # ---------- 1. simulacao ----------
    Titulo '1. SIMULACAO (nada e alterado nesta etapa)'
    [void](Parte 'Simulacao: Windows (jogo)'        'fase2_g_aplicar'          'fase2_g_aplicar.ps1'        '-DryRun')
    [void](Parte 'Simulacao: inicializacao'         'fase2_a_aplicar_DRYRUN'   'fase2_a_aplicar.ps1'        '-DryRun -Itens "WhatsApp,Spotify,ChatGPT,EdgeAutoLaunch,OperaGX,OperaAssistente,Medal,UbisoftTarefa,GooglePlayGames"')
    [void](Parte 'Simulacao: memoria e energia'     'fase4_memoria_energia_DRYRUN' 'fase4_memoria_energia.ps1' '-DryRun')
    [void](Parte 'Simulacao: restos de software'    'fase2_b_aplicar_DRYRUN'   'fase2_b_aplicar.ps1'        '-DryRun')
    [void](Parte 'Simulacao: Urban VPN e orfao'     'fase2_f_aplicar'          'fase2_f_aplicar.ps1'        '-DryRun -UrbanVPN -LDPlayerOrfao')
    [void](Parte 'Simulacao: limpeza para a Lixeira' 'fase2_c_aplicar_DRYRUN'  'fase2_c_aplicar.ps1'        '-DryRun -Itens "codex_instalacoes,codex_anteriores,ubisoft_patches_antigos,roblox_versao_antiga,epic_webcache,discord_cache,instaladores_downloads"')
    Titulo 'Resultado da simulacao'
    foreach ($k in $resultado.Keys) { "{0,-40} {1}" -f $k, $resultado[$k] }
    if ($SoSimular) { 'Somente simulacao pedida. Nada foi alterado.'; $ok = $true; return }

    ''
    'Leia acima o que vai mudar. Desinstaladores (Parsec e Urban VPN) vao abrir a janela deles: confirme neles.'
    $resp = Read-Host 'Digite APLICAR e tecle Enter para continuar (qualquer outra coisa cancela)'
    if ($resp -cne 'APLICAR') { 'Cancelado. Nada foi alterado.'; $ok = $true; return }
    $resultado.Clear()

    # ---------- 2. reparo do WMI (registro de classes do proprio Windows) ----------
    Titulo '2. Reparo do WMI: Restauracao do Sistema e compressao de memoria'
    foreach ($par in @(@('root/default', 'SystemRestore', 'sr.mof'), @('root/Microsoft/Windows/PS_MMAgent', 'PS_MMAgent', 'PS_MMAgent.mof'))) {
        if (ClasseExiste $par[0] $par[1]) { "$($par[1]): ja registrada." ; continue }
        $mof = "$env:windir\System32\wbem\$($par[2])"
        if ((Get-AuthenticodeSignature $mof).Status -ne 'Valid') { "Aviso: $($par[2]) nao tem assinatura propria (normal para .mof); conferindo so o caminho do Windows." }
        $o = & "$env:windir\System32\wbem\mofcomp.exe" $mof 2>&1
        $o | ForEach-Object { "   $_" }
        if (ClasseExiste $par[0] $par[1]) { "$($par[1]): registrada com sucesso." } else { "$($par[1]): AINDA FALTA depois do mofcomp." }
    }

    # ---------- 3. ponto de restauracao ----------
    Titulo '3. Ponto de restauracao'
    if (-not (ClasseExiste 'root/default' 'SystemRestore')) { throw 'A classe SystemRestore continua faltando. Sem ponto de restauracao, nada sera aplicado.' }
    $sr = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\SystemRestore'
    $freqAntes = (Get-ItemProperty -LiteralPath $sr -Name SystemRestorePointCreationFrequency -ErrorAction SilentlyContinue).SystemRestorePointCreationFrequency
    Enable-ComputerRestore -Drive 'C:\' -ErrorAction Stop
    'Restauracao do Sistema ligada no C:.'
    $o = & vssadmin.exe resize shadowstorage /for=C: /on=C: /maxsize=6GB 2>&1; $o | ForEach-Object { "   $_" }
    Set-ItemProperty -LiteralPath $sr -Name SystemRestorePointCreationFrequency -Value 0 -Type DWord
    try {
        Checkpoint-Computer -Description 'OtimizacaoPC antes da FASE 4' -RestorePointType MODIFY_SETTINGS -ErrorAction Stop
    } finally {
        if ($null -eq $freqAntes) { Remove-ItemProperty -LiteralPath $sr -Name SystemRestorePointCreationFrequency -ErrorAction SilentlyContinue }
        else { Set-ItemProperty -LiteralPath $sr -Name SystemRestorePointCreationFrequency -Value $freqAntes -Type DWord }
    }
    $rp = Get-ComputerRestorePoint -ErrorAction Stop | Sort-Object SequenceNumber -Descending | Select-Object -First 1
    if (-not $rp) { throw 'O ponto de restauracao nao apareceu. Nada mais sera aplicado.' }
    $rpData = [Management.ManagementDateTimeConverter]::ToDateTime($rp.CreationTime)
    if ($rpData -lt $inicio.AddMinutes(-5)) { throw "O ponto mais recente e antigo ($rpData). Nada mais sera aplicado." }
    "Ponto de restauracao criado: n. $($rp.SequenceNumber) '$($rp.Description)' em $rpData"
    $resultado['Ponto de restauracao'] = "OK (n. $($rp.SequenceNumber))"

    # ---------- 4. aplicar ----------
    Titulo '4. APLICANDO'
    [void](Parte 'Windows (Modo de Jogo, gravacao)' 'fase2_g_aplicar'            'fase2_g_aplicar.ps1'        '')
    [void](Parte 'Inicializacao'                    'fase2_a_aplicar_APLICAR'    'fase2_a_aplicar.ps1'        '-Itens "WhatsApp,Spotify,ChatGPT,EdgeAutoLaunch,OperaGX,OperaAssistente,Medal,UbisoftTarefa,GooglePlayGames"')
    [void](Parte 'Memoria, energia e TRIM'          'fase4_memoria_energia_APLICAR' 'fase4_memoria_energia.ps1' '')
    [void](Parte 'Restos de software'               'fase2_b_aplicar_APLICAR'    'fase2_b_aplicar.ps1'        '-ConfirmoPontoDeRestauracao')
    [void](Parte 'Urban VPN e servico orfao'        'fase2_f_aplicar'            'fase2_f_aplicar.ps1'        '-UrbanVPN -LDPlayerOrfao')
    [void](Parte 'Limpeza para a Lixeira'           'fase2_c_aplicar_REAL'       'fase2_c_aplicar.ps1'        '-Itens "codex_instalacoes,codex_anteriores,ubisoft_patches_antigos,roblox_versao_antiga,epic_webcache,discord_cache,instaladores_downloads"')

    Titulo 'RESUMO'
    foreach ($k in $resultado.Keys) { "{0,-40} {1}" -f $k, $resultado[$k] }
    "Livre em C: agora: $([math]::Round((New-Object IO.DriveInfo('C')).AvailableFreeSpace / 1GB, 1)) GB (o que foi para a Lixeira so libera espaco quando ela for esvaziada)."
    ''
    'Proximo passo: REINICIAR o PC. Depois, avise o Claude.'
    "Para desfazer tudo: $s\fase4_reverter.ps1 (ou Restauracao do Sistema, ponto 'OtimizacaoPC antes da FASE 4')."
    $ok = -not ($resultado.Values | Where-Object { $_ -notmatch '^OK' })
} catch {
    "ERRO: $($_.Exception.Message)"
} finally {
    if ($ok) { 'FIM OK' } else { 'FIM ERRO' }
    Stop-Transcript | Out-Null
}
