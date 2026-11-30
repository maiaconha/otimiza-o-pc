# FASE 2 (a) - Inicializacao e segundo plano: REVERTER
# Restaura exatamente os valores que existiam antes do fase2_a_aplicar.ps1, a partir de backups\a\<data>\estado_antes.json.
# - StartupApproved: volta o valor original; se o valor nao existia antes, remove so o valor criado pelo script.
# - WhatsApp: volta o State original.
# - Tarefa da Ubisoft e servico do Google Play Games: voltam ao estado original (precisa de administrador).
# Uso:
#   powershell -NoProfile -ExecutionPolicy Bypass -File C:\OtimizacaoPC\scripts\fase2_a_reverter.ps1 -DryRun
#   powershell -NoProfile -ExecutionPolicy Bypass -File C:\OtimizacaoPC\scripts\fase2_a_reverter.ps1
#   (opcional) -Pasta C:\OtimizacaoPC\backups\a\20261109_150000
# Se algo der errado, os arquivos .reg da mesma pasta podem ser importados manualmente (reg import).
param(
    [switch]$DryRun,
    [string]$Pasta = ''
)

$ErrorActionPreference = 'Stop'
$Raiz = 'C:\OtimizacaoPC'
$UsuarioEsperado = 'Admin'
$ts = Get-Date -Format 'yyyyMMdd_HHmmss'
$modo = if ($DryRun) { 'DRYRUN' } else { 'REVERTER' }
New-Item -ItemType Directory -Force -Path "$Raiz\logs" | Out-Null
Start-Transcript -Path "$Raiz\logs\fase2_a_reverter_${modo}_$ts.log" -Force | Out-Null

$ok = $false
try {
    # ---------- Achar o backup ----------
    if (-not $Pasta) {
        $ponteiro = "$Raiz\backups\a\ultimo.txt"
        if (Test-Path -LiteralPath $ponteiro) { $Pasta = (Get-Content -LiteralPath $ponteiro -Raw).Trim() }
        if (-not $Pasta -or -not (Test-Path -LiteralPath $Pasta)) {
            $d = Get-ChildItem -LiteralPath "$Raiz\backups\a" -Directory -ErrorAction SilentlyContinue | Sort-Object Name -Descending | Select-Object -First 1
            if ($d) { $Pasta = $d.FullName }
        }
    }
    $arq = Join-Path $Pasta 'estado_antes.json'
    if (-not $Pasta -or -not (Test-Path -LiteralPath $arq)) { throw "Backup nao encontrado (estado_antes.json). Informe -Pasta." }
    Write-Output "Modo: $modo"
    Write-Output "Backup usado: $Pasta"
    $estado = Get-Content -LiteralPath $arq -Raw -Encoding UTF8 | ConvertFrom-Json
    $acoes = @($estado.Acoes)
    Write-Output "Acoes no backup: $($acoes.Count) (criado em $($estado.Criado) por $($estado.Usuario))"

    # ---------- Conferencias de seguranca ----------
    Add-Type -Namespace OtimPC -Name Pkg -MemberDefinition '[DllImport("kernel32.dll", CharSet=CharSet.Unicode)] public static extern int GetCurrentPackageFullName(ref int packageFullNameLength, System.Text.StringBuilder packageFullName);'
    $len = 0
    $rc = [OtimPC.Pkg]::GetCurrentPackageFullName([ref]$len, $null)
    Write-Output "GetCurrentPackageFullName = $rc"
    if ($rc -ne 15700) { throw "Este PowerShell esta dentro de um pacote MSIX (codigo $rc). O HKCU seria uma copia virtual. Abortado antes de gravar." }
    $ident = [Security.Principal.WindowsIdentity]::GetCurrent()
    if ($ident.Name.Split('\')[-1] -ne $UsuarioEsperado) { throw "Usuario atual '$($ident.Name)' nao e '$UsuarioEsperado'. Abortado." }
    $admin = (New-Object Security.Principal.WindowsPrincipal($ident)).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    Write-Output "Usuario: $($ident.Name) | Elevado: $admin"

    function DeHex([string]$h) { if (-not $h) { return $null }; $b = [byte[]]($h.Split(' ') | ForEach-Object { [Convert]::ToByte($_, 16) }); return ,$b }

    $falhas = 0
    foreach ($a in $acoes) {
        $desc = ''
        try {
            switch ($a.Tipo) {
                'StartupApproved' {
                    if ($a.Original) {
                        $desc = "Restaurar $($a.Nome) = $($a.Original)"
                        if (-not $DryRun) { New-ItemProperty -LiteralPath $a.Chave -Name $a.Nome -Value (DeHex $a.Original) -PropertyType Binary -Force | Out-Null }
                    } else {
                        $desc = "Remover o valor $($a.Nome) criado pelo script (antes nao existia = ligado)"
                        if (-not $DryRun) {
                            $it = Get-Item -LiteralPath $a.Chave
                            if ($it.GetValueNames() -contains $a.Nome) { Remove-ItemProperty -LiteralPath $a.Chave -Name $a.Nome }
                        }
                    }
                }
                'AppStartupTask' {
                    $desc = "Restaurar State = $($a.Original) em $($a.Chave)"
                    if (-not $DryRun) { New-ItemProperty -LiteralPath $a.Chave -Name 'State' -Value ([int]$a.Original) -PropertyType DWord -Force | Out-Null }
                }
                'Tarefa' {
                    $desc = "Reabilitar a tarefa $($a.Nome)"
                    if (-not $admin) { $desc += ' -> PULADO: precisa de administrador'; $falhas++ }
                    elseif (-not $DryRun) { & schtasks.exe /change /tn $a.Nome /enable | Out-Null; if ($LASTEXITCODE -ne 0) { throw "schtasks /change retornou $LASTEXITCODE" } }
                }
                'Servico' {
                    $desc = "Servico $($a.Nome) -> inicio '$($a.Original)'"
                    if (-not $admin) { $desc += ' -> PULADO: precisa de administrador'; $falhas++ }
                    elseif (-not $DryRun) { & sc.exe config $a.Nome start= $a.Original | Out-Null; if ($LASTEXITCODE -ne 0) { throw "sc config retornou $LASTEXITCODE" } }
                }
                default { $desc = "Tipo desconhecido: $($a.Tipo)"; $falhas++ }
            }
            $pref = if ($DryRun) { 'FARIA' } else { 'OK  ' }
            Write-Output ("{0} [{1}] {2}" -f $pref, $a.Item, $desc)
        } catch {
            $falhas++
            Write-Output ("FALHA [{0}] {1}: {2}" -f $a.Item, $desc, $_.Exception.Message)
        }
    }
    if ($DryRun) { Write-Output 'DryRun: nada foi gravado.' }
    else { Write-Output 'Efeito: no proximo logon.' }
    if ($falhas -gt 0) { throw "$falhas item(ns) nao revertido(s). Veja as linhas acima." }
    $ok = $true
} catch {
    Write-Output "ERRO: $($_.Exception.Message)"
} finally {
    if ($ok) { Write-Output 'FIM OK' } else { Write-Output 'FIM ERRO' }
    Stop-Transcript | Out-Null
}
