# Devolve para a raiz do D: as pastas de sistema/Loja que foram parar dentro do D:\Dropbox.
# Mesmo disco = so muda o endereco (instantaneo, nao copia nada). Precisa rodar como administrador.
# Nao muda dono nem permissao de nada.
# Desfazer: mover de volta (nao recomendado: e o que causa o erro de permissao do Dropbox).
param([switch]$DryRun)
$ts = Get-Date -Format 'yyyyMMdd_HHmmss'
Start-Transcript -Path "C:\OtimizacaoPC\logs\devolver_sistema_raiz_D_$ts.log" -Force | Out-Null
$itens = @('WindowsApps', 'WpSystem', 'Program Files', 'WUDownloadCache', 'DumpStack.log')
$erros = 0
"Modo: " + $(if ($DryRun) { 'SIMULACAO' } else { 'MOVER' })
$admin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
"Administrador: $admin"
if (-not $admin -and -not $DryRun) { "Precisa rodar como administrador."; "FIM ERRO"; Stop-Transcript | Out-Null; exit 1 }
foreach ($n in $itens) {
    $de = Join-Path 'D:\Dropbox' $n; $para = Join-Path 'D:\' $n
    if (-not (Test-Path -LiteralPath $de)) { "nao esta no Dropbox: $n"; continue }
    if (Test-Path -LiteralPath $para) { "JA EXISTE na raiz, nao mexi: $para"; $erros++; continue }
    if ($DryRun) { "SIMULACAO: $de -> $para"; continue }
    try { [IO.Directory]::Move($de, $para); "devolvido: $para" }
    catch {
        try { [IO.File]::Move($de, $para); "devolvido: $para" }
        catch { "FALHOU: $n :: $($_.Exception.Message)"; $erros++ }
    }
}
"`nFIM " + $(if ($erros -eq 0) { 'OK' } else { 'ERRO' })
Stop-Transcript | Out-Null
