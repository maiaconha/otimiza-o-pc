# Desfaz mover_para_dropbox.ps1: move de volta para a raiz do D: tudo que esta no CSV indicado (ou no mais recente).
# Atencao: itens que o Dropbox deixou "so na nuvem" voltam como atalhos de nuvem ate serem baixados.
param([string]$Csv = '')
if (-not $Csv) { $Csv = (Get-ChildItem 'C:\OtimizacaoPC\logs' -Filter 'mover_para_dropbox_*.csv' | Sort-Object LastWriteTime | Select-Object -Last 1).FullName }
"Usando $Csv"
foreach ($l in Import-Csv $Csv) {
    if (-not (Test-Path -LiteralPath $l.Destino)) { "nao esta mais no Dropbox: $($l.Destino)"; continue }
    if (Test-Path -LiteralPath $l.Origem) { "ja existe na origem, pulado: $($l.Origem)"; continue }
    try { Move-Item -LiteralPath $l.Destino -Destination $l.Origem -ErrorAction Stop; "voltou: $($l.Origem)" } catch { "FALHOU: $($l.Origem) :: $($_.Exception.Message)" }
}
