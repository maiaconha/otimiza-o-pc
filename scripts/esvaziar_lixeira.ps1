# Esvazia a Lixeira do usuario atual numa unidade (DEFINITIVO). So rodar com "sim" explicito da pessoa.
# Usa a API oficial do Windows (SHEmptyRecycleBin). Com -Orfaos, apaga tambem entradas quebradas ($I sem $R e $R sem $I),
# que o Explorer nao enxerga e por isso nunca saem pelo "Esvaziar Lixeira".
# Uso: esvaziar_lixeira.ps1 -Unidade D [-Orfaos] [-DryRun]
param([Parameter(Mandatory)][ValidatePattern('^[A-Za-z]$')][string]$Unidade, [switch]$Orfaos, [switch]$DryRun)
$raiz = 'C:\OtimizacaoPC'
$ts = Get-Date -Format 'yyyyMMdd_HHmmss'
Start-Transcript -Path "$raiz\logs\esvaziar_lixeira_${Unidade}_$ts.log" -Force | Out-Null
$ok = $false
try {
    $U = $Unidade.ToUpper()
    $sid = ([Security.Principal.WindowsIdentity]::GetCurrent()).User.Value
    $bin = "${U}:\`$Recycle.Bin\$sid"
    function TamBin { (Get-ChildItem $bin -Force -Recurse -File -ErrorAction SilentlyContinue | Measure-Object Length -Sum).Sum }
    function Livre { (New-Object IO.DriveInfo $U).AvailableFreeSpace }
    $l0 = Livre; $b0 = TamBin
    $nI = @(Get-ChildItem $bin -Force -Filter '$I*' -ErrorAction SilentlyContinue).Count
    "Modo: " + $(if ($DryRun) { 'SIMULACAO' } else { 'ESVAZIAR (definitivo)' })
    "Lixeira de ${U}: {0:N2} GB, {1} entradas; ${U}: livre {2:N2} GB" -f ($b0 / 1GB), $nI, ($l0 / 1GB)
    if ($DryRun) { $ok = $true; return }

    Add-Type -Namespace W -Name Sh -MemberDefinition '[DllImport("shell32.dll", CharSet = CharSet.Unicode)] public static extern int SHEmptyRecycleBin(IntPtr hwnd, string root, uint flags);'
    $hr = [W.Sh]::SHEmptyRecycleBin([IntPtr]::Zero, "${U}:\", 7)   # 7 = sem confirmacao, sem barra de progresso, sem som
    "SHEmptyRecycleBin: 0x{0:X8}" -f $hr
    if ($hr -ne 0 -and $hr -ne -2147418113) { "AVISO: retorno diferente de S_OK" }   # 0x8000FFFF = Lixeira ja vazia

    if ($Orfaos) {
        $restam = Get-ChildItem $bin -Force -ErrorAction SilentlyContinue | Where-Object { $_.Name -like '$I*' -or $_.Name -like '$R*' }
        foreach ($x in $restam) {
            $par = if ($x.Name -like '$I*') { '$R' + $x.Name.Substring(2) } else { '$I' + $x.Name.Substring(2) }
            if (-not (Test-Path -LiteralPath (Join-Path $bin $par))) {
                $t = if ($x.PSIsContainer) { (Get-ChildItem -LiteralPath $x.FullName -Recurse -Force -File -ErrorAction SilentlyContinue | Measure-Object Length -Sum).Sum } else { $x.Length }
                try { Remove-Item -LiteralPath $x.FullName -Recurse -Force -ErrorAction Stop; "Orfao apagado: {0} ({1:N2} MB)" -f $x.Name, ($t / 1MB) }
                catch { "Orfao NAO apagado: $($x.Name) :: $($_.Exception.Message)" }
            }
        }
    }
    Start-Sleep -Seconds 2
    $l1 = Livre; $b1 = TamBin
    "Depois: Lixeira de ${U}: {0:N2} GB, {1} entradas; ${U}: livre {2:N2} GB (+{3:N2} GB)" -f ($b1 / 1GB), @(Get-ChildItem $bin -Force -Filter '$I*' -ErrorAction SilentlyContinue).Count, ($l1 / 1GB), (($l1 - $l0) / 1GB)
    $ok = $true
} catch { "ERRO: $($_.Exception.Message)" }
if ($ok) { "`nFIM OK" } else { "`nFIM ERRO" }
Stop-Transcript | Out-Null
