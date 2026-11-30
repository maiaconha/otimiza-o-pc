# fase2_g_reverter.ps1
# Frente (g). Desfaz o que o fase2_g_aplicar.ps1 gravou, usando o estado_antes.json do backup.
#   - Valor que existia antes: volta ao valor e tipo antigos.
#   - Valor que nao existia: e apagado. Chave que nao existia e ficou vazia: e apagada.
#   - Se o valor atual nao for o que o aplicar gravou (a pessoa mudou depois), o item e pulado com aviso.
# -Manifesto: caminho do estado_antes.json (padrao: o mais recente em C:\OtimizacaoPC\backups\g\).
# -DryRun: so mostra o que faria.
# Como rodar (a pessoa clica "Sim" no UAC):
#   Start-Process powershell.exe -Verb RunAs -ArgumentList '-NoProfile -ExecutionPolicy Bypass -File "C:\OtimizacaoPC\scripts\fase2_g_reverter.ps1" -DryRun'
param(
    [switch]$DryRun,
    [string]$Manifesto
)

$ErrorActionPreference = 'Stop'
$ts  = Get-Date -Format 'yyyyMMdd_HHmmss'
$log = "C:\OtimizacaoPC\logs\fase2_g_reverter_$ts.log"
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

try {
    Write-Output "fase2_g_reverter.ps1 | DryRun=$DryRun"

    $id = [Security.Principal.WindowsIdentity]::GetCurrent()
    $isAdmin = (New-Object Security.Principal.WindowsPrincipal($id)).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    Write-Output "Usuario: $($id.Name) | Administrador: $isAdmin"
    if (-not $DryRun -and -not $isAdmin) { throw 'Para reverter, rode como administrador (veja o cabecalho). Nada foi alterado.' }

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

    if ($isAdmin) {
        $donos = @(Get-Process -Name explorer -IncludeUserName -ErrorAction SilentlyContinue | Where-Object { $_.UserName } | ForEach-Object { $_.UserName } | Select-Object -Unique)
        if ($donos.Count -gt 0) {
            Write-Output "Sessao(oes) aberta(s) (explorer): $($donos -join ', ')"
            if ($donos -notcontains $id.Name) { throw "PowerShell elevado como $($id.Name), mas a sessao aberta e de $($donos -join ', '). O HKCU seria o errado. Abortado." }
        } else { Write-Output 'Aviso: nao consegui ler o dono do explorer.exe; conferir no log se o usuario acima e o da pessoa.' }
    }

    # Manifesto
    if (-not $Manifesto) {
        $cand = Get-ChildItem -Path 'C:\OtimizacaoPC\backups\g' -Directory -ErrorAction SilentlyContinue |
            Where-Object { Test-Path -LiteralPath (Join-Path $_.FullName 'estado_antes.json') } |
            Sort-Object Name -Descending | Select-Object -First 1
        if (-not $cand) { throw 'Nenhum estado_antes.json encontrado em C:\OtimizacaoPC\backups\g. Nada a reverter.' }
        $Manifesto = Join-Path $cand.FullName 'estado_antes.json'
    }
    if (-not (Test-Path -LiteralPath $Manifesto)) { throw "Manifesto nao encontrado: $Manifesto" }
    Write-Output "Manifesto: $Manifesto"
    $bruto = [System.IO.File]::ReadAllText($Manifesto) | ConvertFrom-Json
    $itens = @($bruto | ForEach-Object { $_ })
    $aReverter = @($itens | Where-Object { $_.Changed })
    Write-Output "Itens no manifesto: $($itens.Count) | alterados pelo aplicar: $($aReverter.Count)"

    # Backup do estado atual antes de reverter
    if (-not $DryRun -and $aReverter.Count -gt 0) {
        $bk = "C:\OtimizacaoPC\backups\g\${ts}_antes_de_reverter"
        New-Item -ItemType Directory -Path $bk -Force | Out-Null
        $n = 0
        foreach ($c in @($aReverter | ForEach-Object { "$($_.Hive)\$($_.SubKey)" } | Select-Object -Unique)) {
            $n++
            $p = $c.Split('\', 2)
            if ((Ler-Valor $p[0] $p[1] '__nao_existe__').KeyExisted) {
                $arq = Join-Path $bk ("{0:D2}_{1}.reg" -f $n, ($c -replace '[\\ ]', '_'))
                & reg.exe export $c $arq /y /reg:64 | Out-Null
                if ($LASTEXITCODE -ne 0) { throw "reg export falhou para $c (codigo $LASTEXITCODE). Nada foi revertido." }
                Write-Output "Backup do estado atual: $c -> $arq"
            }
        }
    }

    # Reverter na ordem inversa
    $pulados = 0
    for ($i = $aReverter.Count - 1; $i -ge 0; $i--) {
        $e = $aReverter[$i]
        $alvo = "$($e.Hive)\$($e.SubKey) | $($e.Name)"
        $cur = Ler-Valor $e.Hive $e.SubKey $e.Name
        $igualAoGravado = $cur.ValueExisted -and $cur.Kind -eq 'DWord' -and [int64]$cur.Value -eq [int64]$e.NewValue
        if (-not $igualAoGravado) {
            $pulados++
            Write-Output "PULADO (valor atual '$($cur.Value)' nao e o gravado '$($e.NewValue)'; nao sobrescrevo): $alvo"
            continue
        }
        if ($e.ValueExisted) {
            $kind = [Microsoft.Win32.RegistryValueKind]$e.OldKind
            switch ($kind) {
                'DWord'        { $val = [int][int64]$e.OldValue }
                'QWord'        { $val = [int64]$e.OldValue }
                'String'       { $val = [string]$e.OldValue }
                'ExpandString' { $val = [string]$e.OldValue }
                'MultiString'  { $val = [string[]]@($e.OldValue) }
                'Binary'       { $val = [byte[]]@($e.OldValue) }
                default        { throw "Tipo $($e.OldKind) nao suportado em $alvo. Use o .reg do backup." }
            }
            if ($DryRun) { Write-Output "Faria: $alvo -> volta a $($e.OldValue) ($($e.OldKind))" }
            else {
                $base = Abrir-Base $e.Hive
                try { $k = $base.OpenSubKey($e.SubKey, $true); try { $k.SetValue($e.Name, $val, $kind) } finally { $k.Close() } } finally { $base.Close() }
                Write-Output "Revertido: $alvo -> $($e.OldValue) ($($e.OldKind))"
            }
        } else {
            if ($DryRun) { Write-Output "Faria: $alvo -> apagar valor (nao existia antes)" }
            else {
                $base = Abrir-Base $e.Hive
                try { $k = $base.OpenSubKey($e.SubKey, $true); try { $k.DeleteValue($e.Name, $false) } finally { $k.Close() } } finally { $base.Close() }
                Write-Output "Revertido: $alvo -> valor apagado (nao existia antes)"
            }
        }
    }

    # Apagar chaves que o aplicar criou e ficaram vazias
    $criadas = @($aReverter | Where-Object { -not $_.KeyExisted } | ForEach-Object { "$($_.Hive)|$($_.SubKey)" } | Select-Object -Unique)
    foreach ($c in $criadas) {
        $p = $c.Split('|', 2)
        $base = Abrir-Base $p[0]
        try {
            $k = $base.OpenSubKey($p[1], $false)
            if ($null -ne $k) {
                $vazia = ($k.ValueCount -eq 0 -and $k.SubKeyCount -eq 0)
                $k.Close()
                if ($vazia) {
                    if ($DryRun) { Write-Output "Faria: apagar chave vazia criada pelo aplicar: $($p[0])\$($p[1])" }
                    else { $base.DeleteSubKey($p[1], $false); Write-Output "Chave vazia apagada: $($p[0])\$($p[1])" }
                } else { Write-Output "Chave mantida (tem outros valores): $($p[0])\$($p[1])" }
            }
        } finally { $base.Close() }
    }

    if ($DryRun) { Write-Output 'DryRun: nada foi alterado.' }
    else { Write-Output "Reversao concluida. Itens pulados: $pulados. Sair da conta e entrar de novo (ou reiniciar)." }
}
catch {
    $ok = $false
    Write-Output ("ERRO: " + $_.Exception.Message)
}
finally {
    if ($ok) { Write-Output 'FIM OK' } else { Write-Output 'FIM ERRO' }
    Stop-Transcript | Out-Null
}
