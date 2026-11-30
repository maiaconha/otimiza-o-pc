# FASE 2, frente (f): leitura como administrador. SOMENTE LEITURA.
# Nao altera nada no sistema. Grava resultados em C:\OtimizacaoPC\medicoes\f_admin_<data> e o log em C:\OtimizacaoPC\logs.
# Unica acao temporaria: captura de 15 s dos pacotes DNS (porta 53) com o pktmon do proprio Windows, para descobrir
# quais nomes o Spotify consulta sem parar. A captura para sozinha e o filtro e removido no fim.
# Para pular a captura: -SemCapturaDNS
# Como rodar (a pessoa clica "Sim" no UAC):
#   Start-Process powershell.exe -Verb RunAs -ArgumentList '-NoProfile -ExecutionPolicy Bypass -File "C:\OtimizacaoPC\scripts\fase2_f_leitura_admin.ps1"'
param([switch]$SemCapturaDNS)

$ErrorActionPreference = 'Continue'
$base = 'C:\OtimizacaoPC'
$ts = Get-Date -Format 'yyyyMMdd_HHmmss'
$out = Join-Path $base "medicoes\f_admin_$ts"
New-Item -ItemType Directory -Force -Path $out | Out-Null
Start-Transcript -Path (Join-Path $base "logs\fase2_f_leitura_admin_$ts.log") | Out-Null
$falhou = $false

function Secao($t) { Write-Output ''; Write-Output "===== $t =====" }

try {
    $isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    Write-Output "Administrador: $isAdmin"
    if (-not $isAdmin) { throw 'Este script precisa ser aberto como administrador (so leitura).' }

    # 1. Exclusoes do Defender (so leitura)
    Secao 'Defender: exclusoes e ameacas liberadas'
    try {
        $m = Get-MpPreference -ErrorAction Stop
        Write-Output ("ExclusionPath: " + (@($m.ExclusionPath) -join ' ; '))
        Write-Output ("ExclusionProcess: " + (@($m.ExclusionProcess) -join ' ; '))
        Write-Output ("ExclusionExtension: " + (@($m.ExclusionExtension) -join ' ; '))
        Write-Output ("ExclusionIpAddress: " + (@($m.ExclusionIpAddress) -join ' ; '))
        Write-Output ("ThreatIDDefaultAction_Ids: " + (@($m.ThreatIDDefaultAction_Ids) -join ','))
        Write-Output ("ThreatIDDefaultAction_Actions: " + (@($m.ThreatIDDefaultAction_Actions) -join ','))
        Write-Output ("PUAProtection: $($m.PUAProtection)  EnableNetworkProtection: $($m.EnableNetworkProtection)")
    } catch { Write-Output "ERRO Get-MpPreference: $($_.Exception.Message)" }

    # 2. Tarefas agendadas (inclui as que o usuario comum nao enxerga)
    Secao 'Tarefas agendadas: acoes suspeitas e repeticoes curtas'
    $tdir = 'C:\Windows\System32\Tasks'
    $arqs = Get-ChildItem $tdir -Recurse -File -ErrorAction SilentlyContinue
    Write-Output "Arquivos de tarefa: $(@($arqs).Count)"
    $linhas = New-Object System.Collections.Generic.List[string]
    foreach ($a in $arqs) {
        try {
            [xml]$x = Get-Content -LiteralPath $a.FullName -Raw -ErrorAction Stop
            $nome = $a.FullName.Substring($tdir.Length)
            $execs = @($x.Task.Actions.Exec)
            $reps = @($x.Task.Triggers.ChildNodes | ForEach-Object { $_.Repetition.Interval } | Where-Object { $_ })
            $hab = $x.Task.Settings.Enabled
            foreach ($e in $execs) {
                if (-not $e) { continue }
                $cmd = [Environment]::ExpandEnvironmentVariables(("" + $e.Command).Trim('"'))
                $argsTxt = "" + $e.Arguments
                $motivo = @()
                if ("$cmd $argsTxt" -match '\\AppData\\|\\Temp\\|\\ProgramData\\|\\Users\\Public\\') { $motivo += 'pasta de usuario/temp' }
                if ("$cmd $argsTxt" -match '\.(ps1|vbs|vbe|js|jse|bat|cmd|hta)\b|mshta|wscript|cscript|-enc') { $motivo += 'script' }
                foreach ($r in $reps) { if ($r -match '^PT(\d+)M$' -and [int]$matches[1] -le 15) { $motivo += "repete a cada $($matches[1]) min" } }
                if ($cmd -and ($cmd -match '^[A-Za-z]:\\') -and -not (Test-Path -LiteralPath $cmd)) { $motivo += 'executavel ausente' }
                if ($motivo.Count -gt 0) {
                    $sig = ''
                    if ($cmd -and (Test-Path -LiteralPath $cmd)) { $s = Get-AuthenticodeSignature -LiteralPath $cmd -ErrorAction SilentlyContinue; $sig = "$($s.Status) $(($s.SignerCertificate.Subject -split ',')[0])" }
                    $linhas.Add("$nome | habilitada=$hab | $cmd $argsTxt | $($motivo -join ', ') | assinatura: $sig")
                }
            }
        } catch { }
    }
    if ($linhas.Count -eq 0) { Write-Output 'Nenhuma tarefa com sinal suspeito.' } else { $linhas | ForEach-Object { Write-Output $_ } }

    # 3. Filtros e callouts WFP (VPNs, anti-cheat, antivirus registram aqui)
    Secao 'WFP: filtros e callouts'
    $wf = Join-Path $out 'wfp_filters.xml'
    $ws = Join-Path $out 'wfp_state.xml'
    Push-Location $out
    netsh wfp show filters file="$wf" | Out-Null
    netsh wfp show state file="$ws" | Out-Null
    Pop-Location
    try {
        [xml]$fx = Get-Content -LiteralPath $wf -Raw
        $itens = @($fx.wfpdiag.filters.item)
        Write-Output "Total de filtros WFP: $($itens.Count)"
        $itens | Group-Object { "" + $_.displayData.name } | Sort-Object Count -Descending | Select-Object -First 40 | ForEach-Object { Write-Output ("{0,6}  {1}" -f $_.Count, $_.Name) }
        Write-Output '--- Filtros com nome de VPN/terceiros ---'
        $itens | Where-Object { ("" + $_.displayData.name + ' ' + $_.displayData.description) -match 'Tailscale|WireGuard|Wintun|Radmin|Famatech|Urban|OpenVPN|ovpn|Parsec|Vanguard|Riot|EasyAntiCheat|BattlEye|Hyper-V|HNS|Teredo' } |
            Group-Object { "" + $_.displayData.name } | ForEach-Object { Write-Output ("{0,6}  {1}" -f $_.Count, $_.Name) }
    } catch { Write-Output "ERRO ao ler wfp_filters.xml: $($_.Exception.Message)" }
    try {
        [xml]$sx = Get-Content -LiteralPath $ws -Raw
        $prov = @($sx.wfpdiag.providers.item)
        Write-Output "--- Provedores WFP ($($prov.Count)) ---"
        $prov | ForEach-Object { Write-Output ("  {0} | {1}" -f $_.displayData.name, $_.serviceName) }
        $call = @($sx.wfpdiag.callouts.item)
        Write-Output "--- Callouts WFP ($($call.Count)), so os que nao sao da Microsoft pelo nome ---"
        $call | Where-Object { ("" + $_.displayData.name) -notmatch 'Microsoft|Windows|WFP Built-in|MS_|Teredo|IPsec|TCP Template|ALE|Edge Traversal|Stealth|Port Scanning|Policy|Wfp|QoS|Bfe|WFPSAMPLER' } |
            ForEach-Object { Write-Output ("  {0} | camada {1}" -f $_.displayData.name, $_.applicableLayer) }
    } catch { Write-Output "ERRO ao ler wfp_state.xml: $($_.Exception.Message)" }

    # 4. Recursos opcionais do Windows ligados (IIS, MSMQ, WCF, Hyper-V etc.)
    Secao 'Recursos opcionais ligados'
    try {
        $feat = Get-WindowsOptionalFeature -Online -ErrorAction Stop | Where-Object { $_.State -eq 'Enabled' } | Sort-Object FeatureName
        $feat | ForEach-Object { $_.FeatureName } | Set-Content -Path (Join-Path $out 'recursos_ligados.txt') -Encoding UTF8
        Write-Output "Recursos ligados: $(@($feat).Count) (lista completa em recursos_ligados.txt)"
        $feat | Where-Object { $_.FeatureName -match '^(IIS-|MSMQ|WAS-|WCF-|SMB1|Telnet|TFTP|Microsoft-Hyper-V|HypervisorPlatform|VirtualMachinePlatform|Containers|Microsoft-Windows-Subsystem-Linux|NetFx3|NetFx4Extended)' } | ForEach-Object { Write-Output "  $($_.FeatureName)" }
    } catch { Write-Output "ERRO Get-WindowsOptionalFeature: $($_.Exception.Message)" }

    # 5. Tempestade de DNS por TCP (Spotify) e portas
    Secao 'Conexoes TCP para porta 53 e uso de portas'
    $ns = netstat -ano
    $tw53 = @($ns | Where-Object { $_ -match ':53\s+TIME_WAIT' }).Count
    $twAll = @($ns | Where-Object { $_ -match 'TIME_WAIT' }).Count
    $udp = @($ns | Where-Object { $_ -match '^\s*UDP' }).Count
    Write-Output "TIME_WAIT total: $twAll ; TIME_WAIT para porta 53: $tw53 ; UDP abertos: $udp"
    $sp = Get-Process -Name Spotify -ErrorAction SilentlyContinue
    Write-Output "Spotify aberto: $([bool]$sp) ($(@($sp).Count) processos)"
    Write-Output '--- Donos de conexoes :53 ainda abertas (netstat -b, 3 amostras) ---'
    for ($i = 0; $i -lt 3; $i++) {
        $b = netstat -abno -p tcp
        for ($j = 0; $j -lt $b.Count; $j++) { if ($b[$j] -match ':53\s+(SYN_SENT|ESTABLISHED|FIN_WAIT)') { $dono = if ($j + 1 -lt $b.Count) { $b[$j + 1].Trim() } else { '' }; Write-Output "  $($b[$j].Trim())  $dono" } }
        Start-Sleep -Seconds 1
    }

    # 6. Captura curta de DNS (opcional): quais nomes sao consultados
    Secao 'Captura DNS de 15 s (pktmon)'
    if ($SemCapturaDNS) { Write-Output 'Pulada (-SemCapturaDNS).' }
    else {
        $pk = Get-Command pktmon.exe -ErrorAction SilentlyContinue
        if (-not $pk) { Write-Output 'pktmon nao encontrado; captura pulada.' }
        else {
            $existentes = pktmon filter list 2>&1 | Out-String
            if ($existentes -match '(?m)^\s*\d+\s') { Write-Output 'Ja existem filtros do pktmon configurados pela pessoa; captura pulada para nao mexer neles.'; Write-Output $existentes }
            else {
                $etl = Join-Path $out 'dns.etl'
                $txt = Join-Path $out 'dns.txt'
                try {
                    pktmon filter add DNS53 -p 53 | Out-Null
                    pktmon start --capture --pkt-size 256 --file-name "$etl" | Out-Null
                    Start-Sleep -Seconds 15
                } finally {
                    pktmon stop | Out-Null
                    pktmon filter remove | Out-Null
                }
                pktmon format "$etl" -o "$txt" 2>&1 | Out-Null
                if (-not (Test-Path $txt)) { pktmon etl2txt "$etl" --out "$txt" 2>&1 | Out-Null }
                if (Test-Path $txt) {
                    $nomes = Select-String -Path $txt -Pattern '(A|AAAA|HTTPS|SVCB|SRV|TXT|PTR|CNAME)\? ([^\s]+)' -AllMatches | ForEach-Object { $_.Matches } | ForEach-Object { "$($_.Groups[1].Value) $($_.Groups[2].Value)" }
                    Write-Output "Consultas DNS vistas (contando repeticoes entre camadas do pktmon): $(@($nomes).Count)"
                    $nomes | Group-Object | Sort-Object Count -Descending | Select-Object -First 25 | ForEach-Object { Write-Output ("{0,6}  {1}" -f $_.Count, $_.Name) }
                } else { Write-Output 'Nao foi possivel converter a captura para texto.' }
            }
        }
    }

    # 7. Sessoes SMB abertas por outras maquinas (firewall esta desligado)
    Secao 'SMB: sessoes e arquivos abertos por outras maquinas'
    net session 2>&1 | ForEach-Object { Write-Output "  $_" }
    net files 2>&1 | Select-Object -First 20 | ForEach-Object { Write-Output "  $_" }

} catch {
    $falhou = $true
    Write-Output "ERRO: $($_.Exception.Message)"
}

Write-Output ''
Write-Output "Resultados em: $out"
if ($falhou) { Write-Output 'FIM ERRO' } else { Write-Output 'FIM OK' }
Stop-Transcript | Out-Null
