# Aumenta o tamanho INICIAL do arquivo de paginacao do C: (16 GB -> 24 GB), mantendo o maximo em 32 GB.
# Motivo: o Longshot (Zelda) mostrou "Windows has run out of memory (RAM plus the page file)" em 25/11 com 12 GB de RAM.
# Com o inicial maior o limite de memoria do Windows ja comeca em ~36 GB, sem depender de o arquivo crescer na hora.
# Custa ~5 GB a mais de espaco no C: (o arquivo hoje ocupa ~19 GB). Vale depois de reiniciar.
# Uso (elevado):
#   Start-Process powershell.exe -Verb RunAs -ArgumentList '-NoProfile -ExecutionPolicy Bypass -File "C:\OtimizacaoPC\scripts\paginacao_aplicar.ps1" -DryRun'
#   Start-Process powershell.exe -Verb RunAs -ArgumentList '-NoProfile -ExecutionPolicy Bypass -File "C:\OtimizacaoPC\scripts\paginacao_aplicar.ps1"'
# -SemPonto: segue mesmo se o ponto de restauracao falhar (neste PC o WMI da Restauracao do Sistema esta quebrado).
# Desfazer: paginacao_reverter.ps1 (elevado) e reiniciar.
param([switch]$DryRun, [switch]$SemPonto, [int]$InicialMB = 24576, [int]$MaximoMB = 32768)
$ErrorActionPreference = 'Stop'
$raiz = 'C:\OtimizacaoPC'
$stamp = Get-Date -Format 'yyyyMMdd_HHmmss'
Start-Transcript -Path "$raiz\logs\paginacao_aplicar_$stamp.log" | Out-Null
try {
    $admin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    if (-not $admin -and -not $DryRun) { throw 'Precisa rodar como administrador (Start-Process ... -Verb RunAs).' }
    $k = 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management'
    $atual = @((Get-ItemProperty $k).PagingFiles)
    Write-Output "Atual: $($atual -join ' | ')"
    $novo = "C:\pagefile.sys $InicialMB $MaximoMB"
    Write-Output "Novo:  $novo"
    if ($InicialMB -gt $MaximoMB) { throw 'Inicial maior que o maximo.' }
    $livreMB = [math]::Round((New-Object IO.DriveInfo 'C').AvailableFreeSpace / 1MB)
    Write-Output "Livre no C: $livreMB MB"
    if ($livreMB -lt ($InicialMB - 19000 + 10240)) { throw 'Pouco espaco no C: para o arquivo maior com folga de 10 GB.' }
    if ($atual.Count -eq 1 -and $atual[0] -replace '\\\\', '\' -eq $novo) { Write-Output 'Ja esta assim. Nada a fazer.'; Write-Output 'FIM OK'; return }

    # 1) backup do valor (reg export da chave inteira)
    $bk = "$raiz\backups\paginacao_ANTES_$stamp.reg"
    Write-Output "Backup: $bk"
    if (-not $DryRun) {
        $ErrorActionPreference = 'Continue'
        reg.exe export 'HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management' $bk /y 2>$null | Out-Null
        $rc = $LASTEXITCODE; $ErrorActionPreference = 'Stop'
        if ($rc -ne 0 -or -not (Test-Path $bk)) { throw "reg export falhou (codigo $rc)" }
        Set-Content -Path "$raiz\backups\paginacao_ANTES_ultimo.txt" -Value $bk -Encoding ASCII
    }

    # 2) ponto de restauracao
    if (-not $DryRun) {
        try {
            Checkpoint-Computer -Description "Antes da paginacao 24 GB ($stamp)" -RestorePointType MODIFY_SETTINGS -ErrorAction Stop
            Write-Output 'Ponto de restauracao criado.'
        } catch {
            Write-Output "Ponto de restauracao FALHOU: $($_.Exception.Message)"
            if (-not $SemPonto) { throw 'Sem ponto de restauracao. Rode de novo com -SemPonto para seguir so com o backup do registro.' }
            Write-Output 'Seguindo sem ponto (-SemPonto): o backup .reg acima e o paginacao_reverter.ps1 desfazem a mudanca.'
        }
    }

    # 3) aplica
    if ($DryRun) {
        Write-Output 'DryRun: nada foi alterado.'
    } else {
        Set-ItemProperty -Path $k -Name PagingFiles -Type MultiString -Value @($novo)
        Write-Output "Gravado: $(@((Get-ItemProperty $k).PagingFiles) -join ' | ')"
        Write-Output 'Reinicie o PC para valer.'
    }
    Write-Output 'FIM OK'
} catch {
    Write-Output "FIM ERRO: $($_.Exception.Message)"
} finally {
    Stop-Transcript | Out-Null
}
