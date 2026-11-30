# Marca como "somente online" (atributo U, o mesmo do "Liberar espaco"/"Tornar somente online") os itens do D:\Dropbox
# que o Dropbox ja enviou (estado "sincronizado"). Arquivos que ainda nao subiram NAO sao tocados.
# Pastas mantidas no PC (pedido da pessoa): tira o U delas para nunca virarem so online.
# Desfazer: botao direito > "Tornar disponivel off-line", ou attrib -U +P na pasta.
param([switch]$DryRun, [string[]]$Somente = @())
$ts = Get-Date -Format 'yyyyMMdd_HHmmss'
Start-Transcript -Path "C:\OtimizacaoPC\logs\dropbox_somente_online_$ts.log" -Force | Out-Null
$raiz = 'D:\Dropbox'
$manter = @('emuladores sw2', 'Roms', 'Músicas HDD', 'SteamLibrary', '.dropbox.cache')
$manterSub = @('D:\Dropbox\downloads 2025\remy bond unreleased hq')
function Livre { [math]::Round((New-Object IO.DriveInfo 'D').AvailableFreeSpace / 1GB, 2) }
"Modo: " + $(if ($DryRun) { 'SIMULACAO' } else { 'APLICAR' }) + "   livre no D: antes: $(Livre) GB"
$sh = New-Object -ComObject Shell.Application
$alvos = New-Object System.Collections.Generic.List[string]
foreach ($i in $sh.NameSpace($raiz).Items()) {
    if ($manter -contains $i.Name) { continue }
    if ($Somente.Count -and ($Somente -notcontains $i.Name)) { continue }
    if ($i.ExtendedProperty('System.StorageProviderState') -eq 2) { $alvos.Add($i.Path) }
}
# Pasta que contem uma subpasta mantida: aplica nos filhos, menos o mantido
$final = New-Object System.Collections.Generic.List[string]
foreach ($a in $alvos) {
    $dentro = @($manterSub | Where-Object { $_.StartsWith($a + '\', 'OrdinalIgnoreCase') })
    if ($dentro.Count) { Get-ChildItem -LiteralPath $a -Force | Where-Object { $manterSub -notcontains $_.FullName } | ForEach-Object { $final.Add($_.FullName) } }
    else { $final.Add($a) }
}
"Itens sincronizados que viram so online: $($final.Count)"
foreach ($p in $final) {
    if ($DryRun) { "SIMULACAO: $p"; continue }
    $it = Get-Item -LiteralPath $p -Force
    & attrib.exe +U -P "$p" 2>$null | Out-Null
    if ($it.PSIsContainer) { & attrib.exe +U -P "$p\*" /S /D 2>$null | Out-Null }
    "ok: $p"
}
# Mantidos no PC: tira o U (se a pessoa tinha marcado antes) para nao virarem so online
foreach ($m in (@($manter | Where-Object { $_ -ne '.dropbox.cache' } | ForEach-Object { Join-Path $raiz $_ }) + $manterSub)) {
    if (-not (Test-Path -LiteralPath $m)) { continue }
    if ($DryRun) { "SIMULACAO manter no PC: $m"; continue }
    & attrib.exe -U "$m" 2>$null | Out-Null; & attrib.exe -U "$m\*" /S /D 2>$null | Out-Null
    "mantido no PC: $m"
}
"Livre no D: logo depois: $(Livre) GB (o Dropbox libera aos poucos; confira de novo em alguns minutos)"
"FIM OK"
Stop-Transcript | Out-Null
