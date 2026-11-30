# Troca o DNS da placa de rede cabeada (Realtek) por DNS publicos. Precisa de administrador (UAC).
# Motivo (medido em 14/11/2026): o DNS do provedor (138.97.36.34/35 e IPv6 2804:22e4::...) ficou sem responder 87 vezes em 7 dias,
# inclusive para servidores do Xbox; suspeito do erro do Greenlight no meio da partida.
# Antes de aplicar: ponto de restauracao + backup (registro da placa, netsh, ipconfig). Desfazer: scripts\dns_reverter.ps1
# Uso: dns_trocar.ps1 -DryRun   (so mostra)   |   dns_trocar.ps1   (aplica)
param([switch]$DryRun, [string[]]$V4 = @('1.1.1.1', '8.8.8.8'), [string[]]$V6 = @('2606:4700:4700::1111', '2001:4860:4860::8888'))
$ts = Get-Date -Format 'yyyyMMdd_HHmmss'
$modo = if ($DryRun) { 'DRYRUN' } else { 'APLICAR' }
Start-Transcript -Path "C:\OtimizacaoPC\logs\dns_trocar_${modo}_$ts.log" -Force | Out-Null
$ErrorActionPreference = 'Continue'   # netsh/reg sao nativos: com 'Stop' o stderr vira excecao no PS 5.1
$ok = $true
try {
    $nic = [Net.NetworkInformation.NetworkInterface]::GetAllNetworkInterfaces() | Where-Object { $_.Description -match 'Realtek' } | Select-Object -First 1
    if (-not $nic) { throw 'Placa Realtek nao encontrada.' }
    $nome = $nic.Name; $guid = $nic.Id
    "Placa: $($nic.Description) | nome '$nome' | $guid | $($nic.OperationalStatus)"
    $k4 = "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces\$guid"
    $k6 = "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip6\Parameters\Interfaces\$guid"
    $p4 = Get-ItemProperty $k4 -ErrorAction SilentlyContinue; $p6 = Get-ItemProperty $k6 -ErrorAction SilentlyContinue
    "Antes IPv4: fixo='$($p4.NameServer)' DHCP='$($p4.DhcpNameServer)'"
    "Antes IPv6: fixo='$($p6.NameServer)' DHCP='$($p6.Dhcpv6DNSServers -join ' ')'"
    "Novo IPv4: $($V4 -join ', ') | Novo IPv6: $($V6 -join ', ')"
    $cmds = @()
    $cmds += , @('interface', 'ipv4', 'set', 'dnsservers', "name=$nome", 'source=static', "address=$($V4[0])", 'register=primary', 'validate=no')
    for ($i = 1; $i -lt $V4.Count; $i++) { $cmds += , @('interface', 'ipv4', 'add', 'dnsservers', "name=$nome", "address=$($V4[$i])", "index=$($i + 1)", 'validate=no') }
    $cmds += , @('interface', 'ipv6', 'set', 'dnsservers', "name=$nome", 'source=static', "address=$($V6[0])", 'register=primary', 'validate=no')
    for ($i = 1; $i -lt $V6.Count; $i++) { $cmds += , @('interface', 'ipv6', 'add', 'dnsservers', "name=$nome", "address=$($V6[$i])", "index=$($i + 1)", 'validate=no') }
    if ($DryRun) { 'Comandos que seriam executados:'; $cmds | ForEach-Object { '  netsh ' + ($_ -join ' ') } } else {

    $adm = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    if (-not $adm) { throw 'Precisa rodar como administrador.' }
    # backup
    $bk = "C:\OtimizacaoPC\backups\dns\$ts"; New-Item -ItemType Directory -Force $bk | Out-Null
    & reg.exe export ($k4 -replace '^HKLM:', 'HKLM') "$bk\tcpip_ipv4.reg" /y 2>$null | Out-Null; if ($LASTEXITCODE -ne 0) { throw 'backup do registro IPv4 falhou' }
    & reg.exe export ($k6 -replace '^HKLM:', 'HKLM') "$bk\tcpip_ipv6.reg" /y 2>$null | Out-Null; if ($LASTEXITCODE -ne 0) { throw 'backup do registro IPv6 falhou' }
    & netsh.exe interface ipv4 show dnsservers name="$nome" | Out-File "$bk\netsh_ipv4.txt" -Encoding utf8
    & netsh.exe interface ipv6 show dnsservers name="$nome" | Out-File "$bk\netsh_ipv6.txt" -Encoding utf8
    & ipconfig.exe /all | Out-File "$bk\ipconfig_all.txt" -Encoding utf8
    [pscustomobject]@{ Nome = $nome; Guid = $guid; V4Fixo = "$($p4.NameServer)"; V6Fixo = "$($p6.NameServer)" } | ConvertTo-Json | Out-File "$bk\estado_antes.json" -Encoding utf8
    Set-Content 'C:\OtimizacaoPC\backups\dns\ultimo.txt' $bk -Encoding UTF8
    "Backup: $bk"
    # ponto de restauracao
    $pr = & 'C:\OtimizacaoPC\scripts\ponto_restauracao.ps1' -Descricao 'OtimizacaoPC antes de trocar o DNS' | Out-String
    $pr.Trim()
    if ($pr -notmatch 'FIM OK') { throw 'Ponto de restauracao nao foi criado; nada foi mudado.' }
    # aplicar
    foreach ($c in $cmds) { $o = & netsh.exe @c 2>&1 | Out-String; "netsh $($c -join ' ') -> codigo $LASTEXITCODE $($o.Trim())"; if ($LASTEXITCODE -ne 0) { throw "netsh falhou: $($c -join ' ')" } }
    & ipconfig.exe /flushdns | Out-Null
    # conferir
    $p4 = Get-ItemProperty $k4; $p6 = Get-ItemProperty $k6
    "Depois IPv4: fixo='$($p4.NameServer)' | IPv6: fixo='$($p6.NameServer)'"
    if ($p4.NameServer -notmatch [regex]::Escape($V4[0]) -or $p6.NameServer -notmatch [regex]::Escape($V6[0])) { throw 'O DNS novo nao apareceu no registro.' }
    foreach ($d in 'xgpuweb.gssv-play-prod.xboxlive.com', 'user.auth.xboxlive.com', 'login.live.com', 'epicgames.com') {
        $sw = [Diagnostics.Stopwatch]::StartNew(); try { [void][Net.Dns]::GetHostAddresses($d); '  {0,-40} ok {1} ms' -f $d, $sw.ElapsedMilliseconds } catch { $ok = $false; '  {0,-40} FALHOU' -f $d }
    }
    if (-not $ok) { throw 'Algum nome nao resolveu com o DNS novo; rode dns_reverter.ps1' }
    }
} catch { $ok = $false; "ERRO: $($_.Exception.Message)" }
if ($ok) { "`nFIM OK" } else { "`nFIM ERRO" }
Stop-Transcript | Out-Null
