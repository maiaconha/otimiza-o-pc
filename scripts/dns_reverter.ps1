# Desfaz o dns_trocar.ps1: volta o DNS da placa Realtek ao que estava (automatico pelo roteador/provedor, ou o fixo salvo no backup).
# Precisa de administrador. Uso: dns_reverter.ps1 [-Pasta C:\OtimizacaoPC\backups\dns\<data>]
param([string]$Pasta = '')
$ts = Get-Date -Format 'yyyyMMdd_HHmmss'
Start-Transcript -Path "C:\OtimizacaoPC\logs\dns_reverter_$ts.log" -Force | Out-Null
$ErrorActionPreference = 'Continue'
$ok = $true
try {
    if (-not $Pasta) { $Pasta = (Get-Content 'C:\OtimizacaoPC\backups\dns\ultimo.txt' -ErrorAction Stop | Select-Object -First 1).Trim() }
    $antes = Get-Content "$Pasta\estado_antes.json" -Raw -ErrorAction Stop | ConvertFrom-Json
    $nome = $antes.Nome
    "Backup: $Pasta | placa '$nome' | IPv4 fixo antes='$($antes.V4Fixo)' | IPv6 fixo antes='$($antes.V6Fixo)'"
    foreach ($f in @(@{ v = 'ipv4'; fixo = $antes.V4Fixo }, @{ v = 'ipv6'; fixo = $antes.V6Fixo })) {
        $lista = @("$($f.fixo)" -split '[ ,]+' | Where-Object { $_ })
        if ($lista.Count -eq 0) { $cs = , @('interface', $f.v, 'set', 'dnsservers', "name=$nome", 'source=dhcp') }
        else {
            $cs = , @('interface', $f.v, 'set', 'dnsservers', "name=$nome", 'source=static', "address=$($lista[0])", 'register=primary', 'validate=no')
            for ($i = 1; $i -lt $lista.Count; $i++) { $cs += , @('interface', $f.v, 'add', 'dnsservers', "name=$nome", "address=$($lista[$i])", "index=$($i + 1)", 'validate=no') }
        }
        foreach ($c in $cs) { $o = & netsh.exe @c 2>&1 | Out-String; "netsh $($c -join ' ') -> codigo $LASTEXITCODE $($o.Trim())"; if ($LASTEXITCODE -ne 0) { throw "netsh falhou: $($c -join ' ')" } }
    }
    & ipconfig.exe /flushdns | Out-Null
    $g = $antes.Guid
    "Agora IPv4 fixo='$((Get-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces\$g").NameServer)' | IPv6 fixo='$((Get-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip6\Parameters\Interfaces\$g").NameServer)'"
} catch { $ok = $false; "ERRO: $($_.Exception.Message)" }
if ($ok) { "`nFIM OK" } else { "`nFIM ERRO" }
Stop-Transcript | Out-Null
