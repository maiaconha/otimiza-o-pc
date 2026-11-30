# FASE 2 - roda, em sequencia, os 7 scripts SO DE LEITURA que precisam de administrador.
# Cada um grava o proprio log em C:\OtimizacaoPC\logs. Este executor so registra o resultado de cada um.
# Unica acao temporaria: a frente f faz uma captura de 15 s de DNS com o pktmon e remove o filtro no fim.
$raiz = 'C:\OtimizacaoPC'
$ts = Get-Date -Format 'yyyyMMdd_HHmmss'
Start-Transcript -Path "$raiz\logs\fase2_leitura_admin_todas_$ts.log" -Force | Out-Null
$falhas = 0
try {
    $id = [Security.Principal.WindowsIdentity]::GetCurrent()
    if (-not (New-Object Security.Principal.WindowsPrincipal $id).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) { throw 'Precisa rodar como administrador.' }
    foreach ($letra in 'a', 'b', 'd', 'e', 'f', 'g', 'c') {
        $script = "$raiz\scripts\fase2_${letra}_leitura_admin.ps1"
        if (-not (Test-Path $script)) { "[$letra] script nao encontrado"; $falhas++; continue }
        $inicio = Get-Date
        "[$letra] inicio $($inicio.ToString('HH:mm:ss'))"
        $p = Start-Process -FilePath 'powershell.exe' -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$script`"" -WindowStyle Hidden -PassThru
        if (-not $p.WaitForExit(900000)) { "[$letra] AVISO: passou de 15 minutos; seguindo para o proximo."; $falhas++; continue }
        $log = Get-ChildItem "$raiz\logs" -File | Where-Object { $_.LastWriteTime -ge $inicio -and $_.Name -match "fase2_${letra}_" } | Sort-Object LastWriteTime -Descending | Select-Object -First 1
        if ($log -and ((Get-Content $log.FullName -Raw) -cmatch 'FIM OK')) { "[$letra] FIM OK ($([math]::Round(((Get-Date) - $inicio).TotalSeconds)) s) -> $($log.Name)" }
        else { "[$letra] sem FIM OK -> $(if ($log) { $log.Name } else { 'log nao encontrado' })"; $falhas++ }
    }
} catch {
    $falhas++
    "ERRO: $($_.Exception.Message)"
}
if ($falhas -eq 0) { "`nFIM OK" } else { "`nFIM ERRO ($falhas com problema)" }
Stop-Transcript | Out-Null
