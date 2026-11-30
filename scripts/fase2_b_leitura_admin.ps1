# FASE 2 (b) - leitura que so funciona como administrador. SOMENTE LEITURA: nao muda nada.
# Uso (elevado): powershell.exe -NoProfile -ExecutionPolicy Bypass -File C:\OtimizacaoPC\scripts\fase2_b_leitura_admin.ps1
# Mostra: filtros de arquivo carregados (vgk do Riot Vanguard), pacotes de driver de terceiros do escopo (b),
# dispositivos com problema e o historico de instalacao de HidGuardian/ScpVBus/Parsec/ViGEm.

$ErrorActionPreference = 'Continue'
$ts     = Get-Date -Format 'yyyyMMdd_HHmmss'
$logDir = 'C:\OtimizacaoPC\logs'
New-Item -ItemType Directory -Force -Path $logDir | Out-Null
Start-Transcript -Path (Join-Path $logDir ("fase2_b_leitura_admin_{0}.log" -f $ts)) | Out-Null
$script:erros = 0
function Passo([string]$msg) { Write-Host ''; Write-Host ("=== {0} ===" -f $msg) }

try {
    $admin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    Write-Host ("Administrador: {0}" -f $admin)
    if (-not $admin) { throw "Rode elevado: fltmc so funciona como administrador." }

    Passo 'Filtros de sistema de arquivos carregados (fltmc filters)'
    $f = & fltmc.exe filters 2>&1
    $f | ForEach-Object { Write-Host $_ }
    if ($LASTEXITCODE -ne 0) { $script:erros++; Write-Host ("fltmc filters -> codigo {0}" -f $LASTEXITCODE) }

    Passo 'Instancias do vgk por volume (fltmc instances -f vgk)'
    $i = & fltmc.exe instances -f vgk 2>&1
    $i | ForEach-Object { Write-Host $_ }

    Passo 'Pacotes de driver de terceiros do escopo (pnputil /enum-drivers)'
    $txt = (& pnputil.exe /enum-drivers 2>&1) -join "`n"
    $blocos = $txt -split "(?:\r?\n){2,}"
    $sel = $blocos | Where-Object { $_ -match '(?i)nefarius|vigem|hidguardian|benjamin|parsec|apple|riot|scp|hidcerberus|rtkbt|realtek.*bluetooth' }
    Write-Host ("Blocos encontrados: {0}" -f @($sel).Count)
    $sel | ForEach-Object { Write-Host $_; Write-Host '---' }

    Passo 'Dispositivos com problema (pnputil /enum-devices /problem)'
    & pnputil.exe /enum-devices /problem 2>&1 | ForEach-Object { Write-Host $_ }

    Passo 'Estado dos drivers do escopo (sc queryex)'
    foreach ($s in 'HidGuardian', 'ViGEmBus', 'parsecvusba', 'parsecvirtualds', 'vgk', 'AMDRyzenMasterDriverV20', 'Ds3Service', 'HidCerberus.Srv') {
        Write-Host ("-- {0}" -f $s)
        & sc.exe queryex $s 2>&1 | ForEach-Object { if ($_.Trim()) { Write-Host ("   " + $_.Trim()) } }
    }

    Passo 'Historico de instalacao (setupapi.dev.log): HidGuardian, ScpVBus, Parsec, ViGEm'
    $sa = Join-Path $env:windir 'INF\setupapi.dev.log'
    if (Test-Path -LiteralPath $sa) {
        $m = Select-String -LiteralPath $sa -Pattern 'HidGuardian|ScpVBus|parsecvdd|parsecvusba|ViGEmBus' -SimpleMatch:$false -Context 0, 2 -ErrorAction Stop
        Write-Host ("Linhas encontradas: {0} (mostrando as ultimas 40)" -f @($m).Count)
        $m | Select-Object -Last 40 | ForEach-Object { Write-Host ("{0}: {1}" -f $_.LineNumber, $_.Line); $_.Context.PostContext | ForEach-Object { Write-Host ("      " + $_) } }
    } else { Write-Host 'setupapi.dev.log nao encontrado.' }
} catch {
    $script:erros++
    Write-Host ("ERRO: {0}" -f $_.Exception.Message)
} finally {
    if ($script:erros -eq 0) { Write-Host 'FIM OK' } else { Write-Host ("FIM ERRO ({0} erro(s))" -f $script:erros) }
    Stop-Transcript | Out-Null
}
