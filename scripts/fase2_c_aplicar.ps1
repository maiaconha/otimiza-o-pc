# FASE 2 (c) Disco - liberar espaco no C: SEM apagar nada de forma definitiva.
# - Sobras de programas vao para a LIXEIRA (Microsoft.VisualBasic, SendToRecycleBin) e cada uma e conferida pela entrada $I.
# - Caches do Windows: so pela ferramenta oficial (Limpeza de Disco), com a pessoa escolhendo as caixas.
# IMPORTANTE: a Lixeira do C: fica no proprio C:. O espaco so volta quando a PESSOA esvaziar esses itens da Lixeira.
# Nunca toca em: Fortnite, FortniteGame (inclui replays), Easy Anti-Cheat, BattlEye, OneDrive, Windows, Program Files.
#
# Uso (sem administrador):
#   powershell -NoProfile -ExecutionPolicy Bypass -File C:\OtimizacaoPC\scripts\fase2_c_aplicar.ps1 -DryRun
#   powershell -NoProfile -ExecutionPolicy Bypass -File C:\OtimizacaoPC\scripts\fase2_c_aplicar.ps1
#   ... -Itens codex_instalacoes,codex_anteriores       (escolhe os itens)
#   ... -LimpezaDoDisco                                  (abre a Limpeza de Disco oficial no fim)
# Reverter: C:\OtimizacaoPC\scripts\fase2_c_reverter.ps1 (restaura da Lixeira o que esta na lista em backups\c).
param(
    [switch]$DryRun,
    [string[]]$Itens = @('codex_instalacoes', 'codex_anteriores', 'ubisoft_patches_antigos', 'roblox_versao_antiga'),
    [switch]$LimpezaDoDisco,
    [double]$UsoMaximoDaLixeira = 0.90
)

$ErrorActionPreference = 'Stop'
# Aceita a lista separada por virgula quando o script e chamado com -File (que nao divide arrays).
$Itens = @($Itens | ForEach-Object { $_ -split ',' } | ForEach-Object { $_.Trim() } | Where-Object { $_ })
$ts = Get-Date -Format 'yyyyMMdd_HHmmss'
$raiz = 'C:\OtimizacaoPC'
$logDir = Join-Path $raiz 'logs'
$bkDir = Join-Path $raiz 'backups\c'
foreach ($d in $logDir, $bkDir) { if (-not (Test-Path $d)) { New-Item -ItemType Directory -Path $d | Out-Null } }
$modo = if ($DryRun) { 'DRYRUN' } else { 'REAL' }
Start-Transcript -Path (Join-Path $logDir "fase2_c_aplicar_${modo}_$ts.log") | Out-Null
$listaCsv = Join-Path $bkDir "lixeira_$ts.csv"
$ok = $true

# ---------- catalogo de itens (cada um gera a lista de caminhos na hora) ----------
$L = $env:LOCALAPPDATA; $U = $env:USERPROFILE
$catalogo = [ordered]@{
    'codex_instalacoes' = @{
        Descricao = 'Codex (OpenAI): pastas de instalacao temporarias que sobraram (codex-runtime-install-*)'
        Contrapartida = 'Nenhuma esperada: o Codex atual roda do pacote da Loja. Se faltar algo, o Codex baixa de novo.'
        Processos = @('ChatGPT', 'codex', 'codex-computer-use-swift')
        Gerar = { Get-ChildItem -LiteralPath "$U\.cache\codex-runtimes" -Directory -Force -ErrorAction SilentlyContinue | Where-Object { $_.Name -like 'codex-runtime-install-*' } | ForEach-Object FullName }
    }
    'codex_anteriores' = @{
        Descricao = 'Codex (OpenAI): copias de versoes anteriores do runtime (codex-primary-runtime.previous-*)'
        Contrapartida = 'Perde a volta automatica para a versao anterior do runtime do Codex.'
        Processos = @('ChatGPT', 'codex', 'codex-computer-use-swift')
        Gerar = { Get-ChildItem -LiteralPath "$U\.cache\codex-runtimes" -Directory -Force -ErrorAction SilentlyContinue | Where-Object { $_.Name -like 'codex-primary-runtime.previous-*' } | ForEach-Object FullName }
    }
    'ubisoft_patches_antigos' = @{
        Descricao = 'Ubisoft Connect: atualizacoes antigas do proprio launcher (mantem a mais nova)'
        Contrapartida = 'Nenhuma esperada; se precisar, o Ubisoft Connect baixa de novo.'
        Processos = @('UbisoftConnect', 'upc', 'UplayWebCore', 'UbisoftGameLauncher')
        Gerar = {
            $b = "$env:ProgramData\Ubisoft\Ubisoft Game Launcher\patch"
            $num = @(Get-ChildItem -LiteralPath $b -Directory -Force -ErrorAction SilentlyContinue | Where-Object { $_.Name -match '^\d+$' } | Sort-Object { [int]$_.Name })
            if ($num.Count -ge 2) { $num[0..($num.Count - 2)] | ForEach-Object FullName }
        }
    }
    'roblox_versao_antiga' = @{
        Descricao = 'Roblox: versoes antigas do jogador no perfil (mantem a que o atalho do Roblox usa)'
        Contrapartida = 'Nenhuma esperada.'
        Processos = @('RobloxPlayerBeta', 'RobloxStudioBeta', 'Roblox')
        Gerar = {
            $cmd = (Get-ItemProperty 'Registry::HKEY_CLASSES_ROOT\roblox-player\shell\open\command' -ErrorAction SilentlyContinue).'(default)'
            $m = [regex]::Match([string]$cmd, 'Versions\\(version-[0-9a-f]+)\\')
            if ($m.Success) {
                $atual = $m.Groups[1].Value
                Get-ChildItem -LiteralPath "$L\Roblox\Versions" -Directory -Force -ErrorAction SilentlyContinue | Where-Object { $_.Name -like 'version-*' -and $_.Name -ne $atual } | ForEach-Object FullName
            } else { Write-Output '__PULAR__:nao foi possivel identificar a versao atual do Roblox' }
        }
    }
    'roblox_cache' = @{
        Descricao = 'Roblox: cache de conteudo (rbx-storage). Opcional.'
        Contrapartida = 'O Roblox baixa de novo o que precisar; primeiras partidas carregam mais devagar.'
        Processos = @('RobloxPlayerBeta', 'RobloxStudioBeta', 'Roblox')
        Gerar = { $p = "$L\Roblox\rbx-storage"; if (Test-Path -LiteralPath $p) { $p } }
    }
    'discord_cache' = @{
        Descricao = 'Discord e Discord PTB: cache de imagens e codigo. Opcional.'
        Contrapartida = 'Imagens e emojis recarregam na primeira vez.'
        Processos = @('Discord', 'DiscordPTB')
        Gerar = { foreach ($p in "$env:APPDATA\discord\Cache", "$env:APPDATA\discord\Code Cache", "$env:APPDATA\discord\GPUCache", "$env:APPDATA\discordptb\Cache", "$env:APPDATA\discordptb\Code Cache") { if (Test-Path -LiteralPath $p) { $p } } }
    }
    'epic_webcache' = @{
        Descricao = 'Epic Games Launcher: cache da loja (webcache_*), limpeza indicada pela propria Epic. Opcional.'
        Contrapartida = 'A loja da Epic recarrega imagens na primeira abertura.'
        Processos = @('EpicGamesLauncher', 'EpicWebHelper')
        Gerar = { Get-ChildItem -LiteralPath "$L\EpicGamesLauncher\Saved" -Directory -Force -ErrorAction SilentlyContinue | Where-Object { $_.Name -like 'webcache*' } | ForEach-Object FullName }
    }
    'instaladores_downloads' = @{
        Descricao = 'Instaladores guardados em Downloads (ccc2_install_v5.5_24.30.exe e ScpToolkit_Setup.exe). Opcional.'
        Contrapartida = 'Se quiser reinstalar, baixar de novo do site oficial.'
        Processos = @()
        Gerar = { foreach ($n in 'ccc2_install_v5.5_24.30.exe', 'ScpToolkit_Setup.exe') { $p = "$U\Downloads\$n"; if (Test-Path -LiteralPath $p) { $p } } }
    }
}

# ---------- protecoes ----------
$proibidos = @('\\Epic Games\\Fortnite', 'FortniteGame', 'EasyAntiCheat', 'BattlEye', 'OneDrive', '^C:\\Windows', '^C:\\Program Files', '\\Demos\\', 'UnsavedReplay', '\\\$Recycle\.Bin')
$raizesPermitidas = @("$U\", "$env:ProgramData\Ubisoft\")
function Permitido([string]$p) {
    foreach ($x in $proibidos) { if ($p -match $x) { return "proibido pela regra '$x'" } }
    if ($env:OneDrive -and $p.StartsWith($env:OneDrive, [StringComparison]::OrdinalIgnoreCase)) { return 'dentro do OneDrive' }
    $dentro = $false; foreach ($r in $raizesPermitidas) { if ($p.StartsWith($r, [StringComparison]::OrdinalIgnoreCase)) { $dentro = $true } }
    if (-not $dentro) { return 'fora das pastas permitidas' }
    if (-not $p.StartsWith('C:\', [StringComparison]::OrdinalIgnoreCase)) { return 'fora do C:' }
    return ''
}
function Tamanho([string]$p) {
    if ([IO.File]::Exists($p)) { return (New-Object IO.FileInfo($p)).Length }
    $tot = 0L; $pilha = New-Object System.Collections.Stack; $pilha.Push($p)
    while ($pilha.Count -gt 0) {
        $d = $pilha.Pop()
        try { $itens = (New-Object IO.DirectoryInfo($d)).GetFileSystemInfos() } catch { continue }
        foreach ($i in $itens) {
            if (($i.Attributes -band [IO.FileAttributes]::Directory) -ne 0) { if (($i.Attributes -band [IO.FileAttributes]::ReparsePoint) -eq 0) { $pilha.Push($i.FullName) } }
            else { $tot += $i.Length }
        }
    }
    return $tot
}
# Caminhos com mais de ~255 caracteres nao cabem na Lixeira: o Windows ofereceria apagar EM DEFINITIVO.
# Esses itens sao pulados (regra 4). Retorna o maior comprimento de caminho dentro do item.
function MaiorCaminho([string]$p) {
    $max = $p.Length
    if ([IO.File]::Exists($p)) { return $max }
    $pilha = New-Object System.Collections.Stack; $pilha.Push($p)
    while ($pilha.Count -gt 0) {
        $d = $pilha.Pop()
        try { $itens = (New-Object IO.DirectoryInfo($d)).GetFileSystemInfos() } catch { return 9999 }
        foreach ($i in $itens) {
            if ($i.FullName.Length -gt $max) { $max = $i.FullName.Length }
            if ((($i.Attributes -band [IO.FileAttributes]::Directory) -ne 0) -and (($i.Attributes -band [IO.FileAttributes]::ReparsePoint) -eq 0)) { $pilha.Push($i.FullName) }
        }
    }
    return $max
}
function LerI([string]$arq) {
    # Formato $I (Windows 10/11): versao(8) tamanho(8) data FILETIME(8) [v2: n caracteres(4)] caminho UTF-16
    $b = [IO.File]::ReadAllBytes($arq)
    $ver = [BitConverter]::ToInt64($b, 0)
    $tam = [BitConverter]::ToInt64($b, 8)
    $dt = [DateTime]::FromFileTime([BitConverter]::ToInt64($b, 16))
    if ($ver -ge 2) { $n = [BitConverter]::ToInt32($b, 24); $cam = [Text.Encoding]::Unicode.GetString($b, 28, [math]::Max(0, ($n - 1) * 2)) }
    else { $cam = [Text.Encoding]::Unicode.GetString($b, 24, [math]::Min(520, $b.Length - 24)).TrimEnd([char]0) }
    [pscustomobject]@{ Arquivo = (Split-Path $arq -Leaf); Bytes = $tam; Data = $dt; Original = $cam.TrimEnd([char]0) }
}
function GB([double]$b) { [math]::Round($b / 1GB, 2) }
function LivreC { [math]::Round((New-Object IO.DriveInfo('C')).AvailableFreeSpace / 1GB, 2) }

try {
    "Modo: $modo | Inicio: $(Get-Date) | Livre em C: $(LivreC) GB"
    $id = [Security.Principal.WindowsIdentity]::GetCurrent()
    $sid = $id.User.Value
    $binDir = "C:\`$Recycle.Bin\$sid"
    $adm = ([Security.Principal.WindowsPrincipal]$id).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    "Usuario: $($id.Name) | SID: $sid | Elevado: $adm"
    if ($adm) { 'Aviso: nao precisa de administrador. Pode continuar, mas o recomendado e rodar sem elevar.' }

    # ---------- conferencias da Lixeira ----------
    $pol = (Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer' -ErrorAction SilentlyContinue).NoRecycleFiles
    if ($pol -eq 1) { throw 'Politica NoRecycleFiles=1: a Lixeira esta desligada. Nada sera feito.' }
    $volLinha = (mountvol C:\ /L 2>$null | Out-String).Trim()
    $g = [regex]::Match($volLinha, '\{[0-9a-fA-F-]+\}')
    if (-not $g.Success) { throw "Nao consegui descobrir o identificador do volume C: (mountvol: '$volLinha')." }
    $bb = Get-ItemProperty "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\BitBucket\Volume\$($g.Value)" -ErrorAction SilentlyContinue
    if (-not $bb -or -not $bb.MaxCapacity) { throw 'Nao achei o limite da Lixeira de C: no registro. Abra Propriedades da Lixeira uma vez e rode de novo.' }
    if ($bb.NukeOnDelete -eq 1) { throw 'A Lixeira de C: esta como "Nao mover para a Lixeira; remover imediatamente". Nada sera feito.' }
    $capacidade = [double]$bb.MaxCapacity * 1MB
    $usoAtual = if (Test-Path -LiteralPath $binDir) { Tamanho $binDir } else { 0 }
    $orcamento = $capacidade * $UsoMaximoDaLixeira - $usoAtual
    "Lixeira de C:: limite $(GB $capacidade) GB | ja ocupada $(GB $usoAtual) GB | cabe agora (com folga) $(GB ([math]::Max([double]0, [double]$orcamento))) GB"
    'Se passar do limite, o Windows apagaria de vez os itens MAIS ANTIGOS da Lixeira; por isso o script para antes.'

    # ---------- montar a lista ----------
    $plano = New-Object System.Collections.Generic.List[object]
    foreach ($nome in $Itens) {
        if (-not $catalogo.Contains($nome)) { "Item desconhecido ignorado: $nome (validos: $($catalogo.Keys -join ', '))"; continue }
        $c = $catalogo[$nome]
        foreach ($p in @(& $c.Gerar)) {
            if (-not $p) { continue }
            if ($p -like '__PULAR__:*') { "[$nome] pulado: $($p.Substring(10))"; continue }
            $motivo = Permitido $p
            if ($motivo) { "[$nome] RECUSADO ($motivo): $p"; continue }
            $mc = MaiorCaminho $p
            if ($mc -gt 250) { "[$nome] PULADO (caminho de $mc caracteres: o Windows apagaria em definitivo em vez de usar a Lixeira): $p"; continue }
            $plano.Add([pscustomobject]@{ Id = $nome; Caminho = $p; Bytes = (Tamanho $p); Pasta = [IO.Directory]::Exists($p) })
        }
    }
    ''
    'Plano:'
    $plano | Select-Object Id, @{n='GB';e={GB $_.Bytes}}, Caminho | Format-Table -AutoSize | Out-String -Width 250
    $totalPlano = ($plano | Measure-Object Bytes -Sum).Sum
    "Total do plano: $(GB $totalPlano) GB (liberados so quando a pessoa esvaziar estes itens da Lixeira)."

    # ---------- processos que precisam estar fechados ----------
    $abertos = @{}
    foreach ($nome in ($plano | Select-Object -ExpandProperty Id -Unique)) {
        $nomesProc = @($catalogo[$nome].Processos)
        if ($nomesProc.Count -eq 0) { continue }
        $pr = @(Get-Process -Name $nomesProc -ErrorAction SilentlyContinue)
        if ($pr.Count -gt 0) { $abertos[$nome] = ($pr | Select-Object -ExpandProperty Name -Unique) -join ', ' }
    }
    foreach ($k in $abertos.Keys) { "[$k] FECHE antes: $($abertos[$k]). Este grupo sera pulado enquanto estiver aberto." }

    # ---------- executar ----------
    $enviado = 0L; $parouPorLimite = $false
    Add-Type -AssemblyName Microsoft.VisualBasic
    foreach ($item in $plano) {
        if ($abertos.ContainsKey($item.Id)) { continue }
        if (($enviado + $item.Bytes) -gt $orcamento) {
            $parouPorLimite = $true
            "PARADO antes de '$($item.Caminho)' ($(GB $item.Bytes) GB): a Lixeira passaria do limite com folga."
            'Esvazie da Lixeira os itens ja enviados (ou a Lixeira toda, se nada nela for necessario) e rode o script de novo: ele continua do que sobrou.'
            break
        }
        if ($DryRun) { "[DRYRUN] iria para a Lixeira: $($item.Caminho) ($(GB $item.Bytes) GB)"; $enviado += $item.Bytes; continue }

        $antes = @{}
        if (Test-Path -LiteralPath $binDir) { Get-ChildItem -LiteralPath $binDir -Force -Filter '$I*' | ForEach-Object { $antes[$_.Name] = $true } }
        $ui = [Microsoft.VisualBasic.FileIO.UIOption]::AllDialogs          # mostra os avisos do Windows (inclusive "grande demais para a Lixeira": responda NAO)
        $rec = [Microsoft.VisualBasic.FileIO.RecycleOption]::SendToRecycleBin
        $can = [Microsoft.VisualBasic.FileIO.UICancelOption]::ThrowException
        try {
            if ($item.Pasta) { [Microsoft.VisualBasic.FileIO.FileSystem]::DeleteDirectory($item.Caminho, $ui, $rec, $can) }
            else { [Microsoft.VisualBasic.FileIO.FileSystem]::DeleteFile($item.Caminho, $ui, $rec, $can) }
        } catch [System.OperationCanceledException] {
            "Cancelado pela pessoa: $($item.Caminho)"; continue
        }
        if (Test-Path -LiteralPath $item.Caminho) { throw "O item ainda existe depois do envio (talvez parcial, arquivo em uso): $($item.Caminho). Parei para conferir." }
        $novo = Get-ChildItem -LiteralPath $binDir -Force -Filter '$I*' | Where-Object { -not $antes.ContainsKey($_.Name) } | ForEach-Object { LerI $_.FullName } | Where-Object { $_.Original -ieq $item.Caminho } | Sort-Object Data -Descending | Select-Object -First 1
        if (-not $novo) { throw "Nao achei a entrada `$I na Lixeira para: $($item.Caminho). Parei. Confira a Lixeira (a reversao usa a lista $listaCsv)." }
        $arqR = '$R' + $novo.Arquivo.Substring(2)
        $temR = Test-Path -LiteralPath (Join-Path $binDir $arqR)
        if (-not $temR) { throw "Achei $($novo.Arquivo) mas nao o $arqR correspondente. Parei." }
        [pscustomobject]@{ Hora = (Get-Date -Format 's'); Id = $item.Id; Original = $item.Caminho; Bytes = $item.Bytes; ArquivoI = $novo.Arquivo; ArquivoR = $arqR; PastaLixeira = $binDir } | Export-Csv -LiteralPath $listaCsv -Append -NoTypeInformation -Encoding UTF8
        "OK na Lixeira (conferido $($novo.Arquivo) e $arqR): $($item.Caminho) ($(GB $item.Bytes) GB)"
        $enviado += $item.Bytes
    }
    ''
    if ($DryRun) { "[DRYRUN] Total que iria para a Lixeira nesta rodada: $(GB $enviado) GB" }
    else {
        "Total enviado para a Lixeira nesta rodada: $(GB $enviado) GB. Lista para reverter: $listaCsv"
        'Para liberar o espaco: abra a Lixeira, ordene por "Data de exclusao", selecione os itens de hoje desta lista e escolha Excluir (ou Esvaziar a Lixeira, se nada nela for necessario).'
    }

    # ---------- ferramenta oficial: Limpeza de Disco ----------
    'Caches pelo proprio app (fazer a mao, sao as opcoes oficiais):'
    '  Opera GX: Configuracoes > Privacidade > Limpar dados de navegacao > "Imagens e arquivos em cache" (cerca de 0,8 GB).'
    '  Steam: Configuracoes > Navegador da Web > Excluir cache do navegador (cerca de 0,4 GB).'
    '  Spotify: Configuracoes > Armazenamento > Limpar cache.'
    '  NAO limpar o cache de shader da AMD (DxcCache): o Fortnite voltaria a compilar shaders e travar mais nas primeiras partidas.'
    if ($LimpezaDoDisco) {
        if ($DryRun) { '[DRYRUN] Abriria a Limpeza de Disco oficial (cleanmgr /d C:) para a pessoa marcar: Arquivos temporarios, Arquivos de Otimizacao de Entrega, Miniaturas, Relatorios de erros. NAO marcar Downloads nem Lixeira sem conferir.' }
        else {
            $l0 = LivreC
            'Abrindo a Limpeza de Disco. Marque: Arquivos temporarios, Otimizacao de Entrega, Miniaturas, Relatorios de erros. NAO marque Downloads.'
            Start-Process -FilePath "$env:windir\System32\cleanmgr.exe" -ArgumentList '/d C:' -Wait
            "Limpeza de Disco terminou. Livre antes: $l0 GB | depois: $(LivreC) GB"
        }
    }
    if ($parouPorLimite) { 'Rodada incompleta por limite da Lixeira (isso nao e erro).' }
    "Livre em C: agora: $(LivreC) GB"
} catch {
    $ok = $false
    "ERRO: $($_.Exception.Message)"
}
if ($ok) { 'FIM OK' } else { 'FIM ERRO' }
Stop-Transcript | Out-Null
