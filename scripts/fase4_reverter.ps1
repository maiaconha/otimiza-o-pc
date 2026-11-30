# Desfaz a FASE 4, parte por parte, usando os backups mais recentes de cada uma (ordem inversa).
# Rodar: powershell -NoProfile -ExecutionPolicy Bypass -File C:\OtimizacaoPC\scripts\fase4_reverter.ps1 [-DryRun]
# Observacao: programas desinstalados (Parsec, ScpToolkit, Urban VPN) NAO voltam sozinhos; o backup guarda os dados
# deles, mas reinstalar e baixar do site oficial. A alternativa completa e a Restauracao do Sistema.
param([switch]$DryRun)

$raiz = 'C:\OtimizacaoPC'
$s = "$raiz\scripts"
$id = [Security.Principal.WindowsIdentity]::GetCurrent()
if (-not (New-Object Security.Principal.WindowsPrincipal $id).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    $extra = if ($DryRun) { ' -DryRun' } else { '' }
    Start-Process powershell.exe -Verb RunAs -ArgumentList "-NoProfile -ExecutionPolicy Bypass -NoExit -File `"$PSCommandPath`"$extra"
    return
}
$ts = Get-Date -Format 'yyyyMMdd_HHmmss'
Start-Transcript -Path "$raiz\logs\fase4_reverter_$ts.log" -Force | Out-Null
$dr = if ($DryRun) { '-DryRun' } else { '' }

function Mais-Recente([string]$pasta, [string]$filtro, [switch]$Diretorio) {
    $itens = if ($Diretorio) { Get-ChildItem $pasta -Directory -ErrorAction SilentlyContinue } else { Get-ChildItem $pasta -File -Filter $filtro -ErrorAction SilentlyContinue }
    $itens | Sort-Object Name -Descending | Select-Object -First 1
}
function Rodar([string]$nome, [string]$arquivo, [string]$argumentos) {
    ''; "===== $nome ====="
    & powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$s\$arquivo" $argumentos.Split(' ', [StringSplitOptions]::RemoveEmptyEntries)
}

$c = Mais-Recente "$raiz\backups\c" 'lixeira_*.csv'
if ($c) { Rodar 'Limpeza (volta da Lixeira)' 'fase2_c_reverter.ps1' "-Lista $($c.FullName) $dr" } else { 'Limpeza: nada a reverter.' }
$f = Mais-Recente "$raiz\backups\f" '' -Diretorio
if ($f) { Rodar 'Urban VPN e servico orfao' 'fase2_f_reverter.ps1' "-Backup $($f.FullName) $dr" } else { 'Urban VPN/orfao: nada a reverter.' }
$b = Mais-Recente "$raiz\backups\b" '' -Diretorio
if ($b) { Rodar 'Restos de software' 'fase2_b_reverter.ps1' "-PastaBackup $($b.FullName) $dr" } else { 'Restos de software: nada a reverter.' }
if (Test-Path "$raiz\backups\fase4_energia\ultimo.txt") { Rodar 'Memoria e energia' 'fase4_memoria_energia_reverter.ps1' $dr } else { 'Memoria e energia: nada a reverter.' }
$a = Mais-Recente "$raiz\backups\a" '' -Diretorio
if ($a) { Rodar 'Inicializacao' 'fase2_a_reverter.ps1' "-Pasta $($a.FullName) $dr" } else { 'Inicializacao: nada a reverter.' }
$g = Mais-Recente "$raiz\backups\g" '' -Diretorio
if ($g) { Rodar 'Windows (jogo)' 'fase2_g_reverter.ps1' "-Manifesto $($g.FullName)\estado_antes.json $dr" } else { 'Windows: nada a reverter.' }
''
'Confira os FIM OK acima. Depois, reinicie o PC.'
'FIM OK'
Stop-Transcript | Out-Null
