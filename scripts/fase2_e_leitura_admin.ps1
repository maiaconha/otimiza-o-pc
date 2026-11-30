# fase2_e_leitura_admin.ps1
# FASE 2 (e) - Drivers de dispositivo. SOMENTE LEITURA: este script nao altera, nao instala e nao remove nada.
# Le apenas o que exige administrador: relatorios de travamento da placa de video (LiveKernelReports),
# despejos de memoria e a lista de drivers pelo DISM (conferencia cruzada com o pnputil).
#
# Como executar (a pessoa executa e clica "Sim" no UAC):
#   Start-Process powershell.exe -Verb RunAs -ArgumentList '-NoProfile -ExecutionPolicy Bypass -File "C:\OtimizacaoPC\scripts\fase2_e_leitura_admin.ps1"'
# Resultado: C:\OtimizacaoPC\logs\fase2_e_leitura_admin_<data>.log (termina com FIM OK ou FIM ERRO)

$ErrorActionPreference = 'Continue'
$pastaLogs = 'C:\OtimizacaoPC\logs'
$carimbo = Get-Date -Format 'yyyyMMdd_HHmmss'
$arquivoLog = Join-Path $pastaLogs "fase2_e_leitura_admin_$carimbo.log"
Start-Transcript -Path $arquivoLog | Out-Null
$houveErro = $false

try {
    $principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
    $ehAdmin = $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    "Executado como administrador: $ehAdmin"
    if (-not $ehAdmin) {
        "Este script precisa ser executado como administrador. Nada foi lido."
        $houveErro = $true
    }
    else {
        $inicio = (Get-Date).AddDays(-60)

        "`n=== 1. LiveKernelReports (travamentos da placa de video recuperados pelo Windows) ==="
        $lkr = 'C:\Windows\LiveKernelReports'
        if (Test-Path $lkr) {
            $arqs = Get-ChildItem $lkr -Recurse -File -ErrorAction SilentlyContinue
            "Total de arquivos: $(@($arqs).Count)"
            $arqs | Group-Object { $_.Directory.Name } | Sort-Object Name | ForEach-Object {
                $ult = ($_.Group | Sort-Object LastWriteTime -Descending | Select-Object -First 1).LastWriteTime
                "  Pasta {0,-20} {1,4} arquivo(s), mais recente em {2:yyyy-MM-dd HH:mm}" -f $_.Name, $_.Count, $ult
            }
            "Ultimos 40 arquivos:"
            $arqs | Sort-Object LastWriteTime -Descending | Select-Object -First 40 |
                Format-Table @{n='Data';e={$_.LastWriteTime.ToString('yyyy-MM-dd HH:mm:ss')}}, @{n='MB';e={[math]::Round($_.Length/1MB,1)}}, FullName -AutoSize |
                Out-String -Width 250
        }
        else { "Pasta $lkr nao existe." }

        "`n=== 2. Despejos de memoria (tela azul) ==="
        foreach ($p in 'C:\Windows\MEMORY.DMP', 'C:\Windows\Minidump') {
            if (Test-Path $p) {
                Get-ChildItem $p -File -ErrorAction SilentlyContinue |
                    Format-Table @{n='Data';e={$_.LastWriteTime.ToString('yyyy-MM-dd HH:mm:ss')}}, @{n='MB';e={[math]::Round($_.Length/1MB,1)}}, FullName -AutoSize |
                    Out-String -Width 250
            }
            else { "$p nao existe." }
        }

        "`n=== 3. Relatorios do Windows Error Reporting ligados a kernel, video ou AMD (60 dias) ==="
        foreach ($w in 'C:\ProgramData\Microsoft\Windows\WER\ReportArchive', 'C:\ProgramData\Microsoft\Windows\WER\ReportQueue') {
            if (Test-Path $w) {
                $r = Get-ChildItem $w -Directory -ErrorAction SilentlyContinue |
                    Where-Object { $_.LastWriteTime -ge $inicio -and $_.Name -match 'LiveKernel|Kernel|BlueScreen|amd|atie|Radeon|Fortnite|lichii' }
                "$w : $(@($r).Count) pasta(s)"
                $r | Sort-Object LastWriteTime -Descending | Select-Object -First 30 |
                    Format-Table @{n='Data';e={$_.LastWriteTime.ToString('yyyy-MM-dd HH:mm')}}, Name -AutoSize | Out-String -Width 250
            }
        }

        "`n=== 4. Lista de drivers de terceiros pelo DISM (conferencia com o pnputil) ==="
        $dism = & dism.exe /online /get-drivers /format:table /english 2>&1
        $dism | Out-String -Width 250

        "`n=== 5. Arquivos do driver de video em uso (versao e assinatura) ==="
        $pasta = Get-ChildItem 'C:\Windows\System32\DriverStore\FileRepository' -Directory -Filter 'u0201039.inf_amd64_*' -ErrorAction SilentlyContinue
        foreach ($d in $pasta) {
            foreach ($nome in 'amdkmdag.sys', 'amdxx64.dll', 'amdvlk64.dll', 'atieclxx.exe', 'atiesrxx.exe') {
                $f = Get-ChildItem $d.FullName -Recurse -File -Filter $nome -ErrorAction SilentlyContinue | Select-Object -First 1
                if ($f) {
                    $sig = Get-AuthenticodeSignature -FilePath $f.FullName
                    "{0,-14} {1,-22} assinatura={2} ({3})" -f $nome, $f.VersionInfo.FileVersion, $sig.Status, $sig.SignerCertificate.Subject
                }
            }
        }
    }
}
catch {
    $houveErro = $true
    "ERRO: $($_.Exception.Message)"
}

if ($houveErro) { 'FIM ERRO' } else { 'FIM OK' }
Stop-Transcript | Out-Null
