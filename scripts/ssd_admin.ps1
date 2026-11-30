# Limpeza do SSD que precisa de administrador (a pessoa clica "Sim" no UAC).
#  1) Desinstala pelo desinstalador oficial: Ferramentas de Build do Visual Studio 2026, Windows SDK 10.0.26100 e Windows SDK AddOn
#     (instalados em 12/11 so para compilar o eglantine; compilacao cancelada).
#  2) Manda para a Lixeira 3 versoes antigas do Roblox em C:\Program Files\Roblox\Versions (fica a do atalho e a outra de 23/10).
#  3) Arquivo de paginacao: de fixo 18432/36864 MB para 8192/24576 MB (nao desliga; vale depois de reiniciar).
# Uso: ssd_admin.ps1 [-DryRun] [-SemBuildTools] [-SemRoblox] [-SemPaginacao]
# Reversao: paginacao_reverter.ps1 (paginacao); Build Tools/SDK se reinstalam pelo proprio eglantine ou winget; Roblox: restaurar da Lixeira.
param([switch]$DryRun, [switch]$SemBuildTools, [switch]$SemRoblox, [switch]$SemPaginacao)
$raiz = 'C:\OtimizacaoPC'
$ts = Get-Date -Format 'yyyyMMdd_HHmmss'
Start-Transcript -Path "$raiz\logs\ssd_admin_$ts.log" -Force | Out-Null
$ok = $true
function Livre { [math]::Round((New-Object IO.DriveInfo 'C').AvailableFreeSpace / 1GB, 2) }
function Rodar($exe, $argumentos, $nome, $limiteMin = 30) {
    if (-not (Test-Path -LiteralPath $exe)) { "  $nome`: desinstalador nao encontrado ($exe), pulado"; return $true }
    if ($DryRun) { "  SIMULACAO: `"$exe`" $argumentos"; return $true }
    $t0 = Get-Date
    $p = Start-Process -FilePath $exe -ArgumentList $argumentos -PassThru
    if (-not $p.WaitForExit($limiteMin * 60000)) { "  $nome`: AINDA RODANDO apos $limiteMin min (deixado rodando)"; return $false }
    "  {0}: codigo {1} em {2:N0} s" -f $nome, $p.ExitCode, ((Get-Date) - $t0).TotalSeconds
    return ($p.ExitCode -in 0, 3010, 1605, 1614)
}
try {
    $adm = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    if (-not $adm) { throw 'precisa ser executado como administrador' }
    "Modo: " + $(if ($DryRun) { 'SIMULACAO' } else { 'APLICAR' })
    $l0 = Livre; "C: livre antes: $l0 GB"
    if (-not $DryRun) {
        try { Checkpoint-Computer -Description "OtimizacaoPC ssd_admin $ts" -RestorePointType MODIFY_SETTINGS -ErrorAction Stop; "Ponto de restauracao criado." }
        catch { "AVISO: ponto de restauracao nao criado: $($_.Exception.Message)" }
    }

    if (-not $SemBuildTools) {
        "`n--- 1) Build Tools + Windows SDK ---"
        $vs = 'C:\Program Files (x86)\Microsoft Visual Studio\Installer\setup.exe'
        $bt = 'C:\Program Files (x86)\Microsoft Visual Studio\18\BuildTools'
        if (Test-Path -LiteralPath $bt) { if (-not (Rodar $vs "uninstall --installPath `"$bt`" --quiet --norestart" 'Build Tools 2026')) { $ok = $false } } else { "  Build Tools ja nao existe" }
        $sdk = Get-ItemProperty 'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*', 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*' -ErrorAction SilentlyContinue | Where-Object { $_.DisplayName -like 'Windows Software Development Kit - Windows 10.0.26100*' } | Select-Object -First 1
        if ($sdk -and $sdk.QuietUninstallString -match '^"([^"]+)"\s*(.*)$') { if (-not (Rodar $Matches[1] ($Matches[2] + ' /norestart') 'Windows SDK')) { $ok = $false } } else { "  Windows SDK: entrada nao encontrada" }
        $addon = Get-ItemProperty 'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\{25857977-2CF7-4941-8C70-A1EB1FC71402}', 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\{25857977-2CF7-4941-8C70-A1EB1FC71402}' -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($addon) { if (-not (Rodar "$env:SystemRoot\System32\msiexec.exe" '/x {25857977-2CF7-4941-8C70-A1EB1FC71402} /qn /norestart' 'Windows SDK AddOn')) { $ok = $false } } else { "  SDK AddOn ja nao existe" }
        "  C: livre agora: $(Livre) GB"
    }

    if (-not $SemRoblox) {
        "`n--- 2) Versoes antigas do Roblox ---"
        $atalho = 'version-9ac8595712b447a7'; $manter = @($atalho, 'version-11f155f3450f4c8e')
        $velhas = Get-ChildItem 'C:\Program Files\Roblox\Versions' -Directory -ErrorAction SilentlyContinue | Where-Object { $_.Name -like 'version-*' -and $manter -notcontains $_.Name } | ForEach-Object FullName
        if (Get-Process RobloxPlayerBeta, RobloxStudioBeta -ErrorAction SilentlyContinue) { "  Roblox aberto: pulado" }
        elseif ($velhas) { $a = @{ Itens = [string[]]$velhas }; if ($DryRun) { $a.DryRun = $true }; & "$raiz\scripts\lixeira_mover.ps1" @a | Where-Object { $_ -match 'Unidade|Lixeira com|PULADO|ERRO|ATENCAO|SIMULACAO' } }
        else { "  nada para mover" }
    }

    if (-not $SemPaginacao) {
        "`n--- 3) Arquivo de paginacao ---"
        $k = 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management'
        "  Atual: " + ((Get-ItemProperty $k).PagingFiles -join ' | ')
        $novo = 'c:\pagefile.sys 8192 24576'
        if ($DryRun) { "  SIMULACAO: gravaria $novo" }
        else {
            $bk = "$raiz\backups\paginacao\$ts"; New-Item -ItemType Directory -Force $bk | Out-Null
            $ErrorActionPreference = 'Continue'
            & reg.exe export 'HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management' "$bk\MemoryManagement.reg" /y 2>$null | Out-Null
            $cod = $LASTEXITCODE; $ErrorActionPreference = 'Stop'
            if ($cod -ne 0) { throw "reg export falhou ($cod); paginacao NAO alterada" }
            Set-ItemProperty -Path $k -Name PagingFiles -Value ([string[]]@($novo)) -Type MultiString
            "  Gravado: " + ((Get-ItemProperty $k).PagingFiles -join ' | ') + "  (backup $bk)"
            "  Vale depois de REINICIAR: C:\pagefile.sys cai de 18 GB para 8 GB."
        }
    }
    "`nC: livre: antes $l0 GB -> agora $(Livre) GB (mais ~10 GB depois de reiniciar, pela paginacao)"
} catch { "ERRO: $($_.Exception.Message)"; $ok = $false }
if ($ok) { "`nFIM OK" } else { "`nFIM ERRO" }
Stop-Transcript | Out-Null
