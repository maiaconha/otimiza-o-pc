# Move TUDO da raiz do D: para D:\Dropbox (mesmo disco = so muda o endereco, instantaneo). Pedido da pessoa: "pode mandar tudo".
# Pula pastas de sistema/Loja que o Windows nao deixa mover ou que quebrariam apps.
# Grava a lista do que foi movido (CSV) para poder desfazer com mover_para_dropbox_desfazer.ps1.
param([switch]$DryRun)
$ts = Get-Date -Format 'yyyyMMdd_HHmmss'
Start-Transcript -Path "C:\OtimizacaoPC\logs\mover_para_dropbox_$ts.log" -Force | Out-Null
$destino = 'D:\Dropbox'
$pular = @('$RECYCLE.BIN', 'System Volume Information', 'Dropbox', 'WindowsApps', 'WpSystem', 'Program Files', 'Recovery', 'WUDownloadCache',
           'pagefile.sys', 'swapfile.sys', 'hiberfil.sys', 'DumpStack.log.tmp', 'DumpStack.log', '.GamingRoot', 'Opera Passwords.csv')
$csv = "C:\OtimizacaoPC\logs\mover_para_dropbox_$ts.csv"
$ok = 0; $falhas = New-Object System.Collections.Generic.List[string]; $lista = New-Object System.Collections.Generic.List[object]
"Modo: " + $(if ($DryRun) { 'SIMULACAO' } else { 'MOVER' })
# O arquivo de senhas do Opera nao vai para a nuvem: sai da pasta do backup e fica na raiz do D:
$senhas = 'D:\BACKUP antes de formatar 2026-11-12\Opera Passwords.csv'
if ((Test-Path -LiteralPath $senhas) -and -not $DryRun) { Move-Item -LiteralPath $senhas -Destination 'D:\Opera Passwords.csv' -Force; "Opera Passwords.csv tirado do backup -> D:\Opera Passwords.csv (NAO vai para o Dropbox)" }
foreach ($it in Get-ChildItem -LiteralPath 'D:\' -Force) {
    if ($pular -contains $it.Name) { "PULADO (sistema/protegido): $($it.Name)"; continue }
    $alvo = Join-Path $destino $it.Name
    if (Test-Path -LiteralPath $alvo) { $falhas.Add("JA EXISTE no Dropbox (nao mexi): $($it.Name)"); continue }
    if ($DryRun) { "SIMULACAO: $($it.FullName) -> $alvo"; continue }
    try { Move-Item -LiteralPath $it.FullName -Destination $alvo -ErrorAction Stop; $ok++; $lista.Add([pscustomobject]@{ Origem = $it.FullName; Destino = $alvo }) }
    catch { $falhas.Add("FALHOU: $($it.Name) :: $($_.Exception.Message)") }
}
$lista | Export-Csv -Path $csv -NoTypeInformation -Encoding UTF8
"`nMovidos: $ok   (lista para desfazer: $csv)"
if ($falhas.Count) { "Nao movidos: $($falhas.Count)"; $falhas | ForEach-Object { "  $_" } }
"`nFIM " + $(if ($falhas.Count -eq 0) { 'OK' } else { 'COM PENDENCIAS' })
Stop-Transcript | Out-Null
