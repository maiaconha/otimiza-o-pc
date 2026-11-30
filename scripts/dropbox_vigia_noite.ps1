# Vigia do Dropbox durante a noite (pedido da pessoa: "qualquer erro ou interrupcao resolva e conserte").
# A cada -IntervaloMin: grava upload, leitura do Dropbox no disco, espaco livre e processos em medicoes\dropbox_noite_<data>.txt.
# Conserta sozinho, so com acoes reversiveis:
#   - Dropbox fechado/caiu -> abre de novo (ate 3 vezes seguidas; se nao subir, para e avisa)
#   - parado 60 min (sem upload e sem ler o disco) -> reinicia o Dropbox uma vez a cada 3 h; se continuar parado mais 60 min, para e avisa (pode ter terminado)
#   - pouco espaco (D: < 1,5 GB ou C: < 3 GB) -> para e avisa (nada e apagado aqui)
# Mantem o PC acordado enquanto roda (SetThreadExecutionState; nenhuma configuracao e alterada). Codigos de saida: 0 fim do prazo, 2 Dropbox nao sobe,
# 3 parado mesmo apos reinicio, 4 pouco espaco no D:, 5 pouco espaco no C:.
param([double]$Horas = 10, [int]$IntervaloMin = 10)
$ts = Get-Date -Format 'yyyyMMdd_HHmmss'
$out = "C:\OtimizacaoPC\medicoes\dropbox_noite_$ts.txt"
function Log($t) { $l = "$(Get-Date -Format 'dd/MM HH:mm') $t"; Add-Content -Path $out -Value $l -Encoding UTF8; $l }
Add-Type -Namespace W -Name Pwr -MemberDefinition '[DllImport("kernel32.dll")] public static extern uint SetThreadExecutionState(uint f);'
[void][W.Pwr]::SetThreadExecutionState([uint32]2147483649)   # ES_CONTINUOUS | ES_SYSTEM_REQUIRED: o PC nao suspende enquanto o vigia roda (a tela pode apagar)
$exe = (Get-Process Dropbox -ErrorAction SilentlyContinue | Where-Object Path | Select-Object -First 1).Path
if (-not $exe) { $exe = (Get-AppxPackage DropboxInc.Dropbox -ErrorAction SilentlyContinue).InstallLocation + '\Dropbox.exe' }
$nic = [Net.NetworkInformation.NetworkInterface]::GetAllNetworkInterfaces() | Where-Object { $_.Description -match 'Realtek' } | Select-Object -First 1
function Enviados { try { $nic.GetIPStatistics().BytesSent } catch { 0 } }
function LeituraDropbox { (Get-CimInstance Win32_Process -Filter "Name='Dropbox.exe'" -ErrorAction SilentlyContinue | Measure-Object ReadTransferCount -Sum).Sum }
function AbrirDropbox { try { Start-Process $exe -ErrorAction Stop; Start-Sleep 60; return [bool](Get-Process Dropbox -ErrorAction SilentlyContinue) } catch { Log "falha ao abrir: $($_.Exception.Message)"; return $false } }
Log "vigia iniciado por $Horas h, leitura a cada $IntervaloMin min | Dropbox: $exe"
$fim = (Get-Date).AddHours($Horas); $paradoMin = 0; $ultReinicio = [datetime]::MinValue; $falhasAbrir = 0; $paradoPosReinicio = $false
$e0 = Enviados; $l0 = LeituraDropbox; $t0 = Get-Date
while ((Get-Date) -lt $fim) {
    Start-Sleep ($IntervaloMin * 60)
    $agora = Get-Date; $seg = ($agora - $t0).TotalSeconds
    $e1 = Enviados; $l1 = LeituraDropbox
    $up = [math]::Max([double]0, [double]($e1 - $e0)) / $seg / 1MB; $rd = if ($l1 -ge $l0) { ($l1 - $l0) / $seg / 1MB } else { 0 }   # [double]: mais de 2 GB no intervalo estourava o Int32 (erro de 14/11 07:30)
    $e0 = $e1; $l0 = $l1; $t0 = $agora
    $procs = @(Get-Process Dropbox -ErrorAction SilentlyContinue).Count
    $livreD = (New-Object IO.DriveInfo 'D').AvailableFreeSpace / 1GB; $livreC = (New-Object IO.DriveInfo 'C').AvailableFreeSpace / 1GB
    Log ("upload {0:N2} MB/s ({1:N1} GB no intervalo) | Dropbox lendo {2:N2} MB/s | livre D: {3:N1} GB C: {4:N1} GB | processos {5}" -f $up, ($up * $seg / 1024), $rd, $livreD, $livreC, $procs)
    if ($livreD -lt 1.5) { Log "POUCO ESPACO NO D: ($([math]::Round($livreD,2)) GB): parando para o Claude resolver"; exit 4 }
    if ($livreC -lt 3) { Log "POUCO ESPACO NO C: ($([math]::Round($livreC,2)) GB): parando para o Claude resolver"; exit 5 }
    if ($procs -eq 0) {
        Log 'Dropbox FECHADO: abrindo de novo'
        if (AbrirDropbox) { Log 'Dropbox aberto de novo'; $falhasAbrir = 0 } else { $falhasAbrir++; Log "nao abriu ($falhasAbrir)"; if ($falhasAbrir -ge 3) { Log 'Dropbox nao sobe: parando para o Claude resolver'; exit 2 } }
        continue
    }
    if ($up -lt 0.05 -and $rd -lt 0.2) { $paradoMin += $IntervaloMin } else { $paradoMin = 0; $paradoPosReinicio = $false }
    if ($paradoMin -ge 60) {
        if ($paradoPosReinicio) { Log 'continua parado 60 min depois de reiniciar: pode ter terminado ou travado; parando para o Claude conferir'; exit 3 }
        if (($agora - $ultReinicio).TotalHours -ge 3) {
            Log 'PARADO ha 60 min (sem upload e sem ler o disco): reiniciando o Dropbox'
            Get-Process Dropbox -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue; Start-Sleep 10
            if (AbrirDropbox) { Log 'Dropbox reiniciado' } else { Log 'Dropbox nao voltou apos reiniciar'; exit 2 }
            $ultReinicio = Get-Date; $paradoMin = 0; $paradoPosReinicio = $true
        }
    }
}
Log 'fim do prazo do vigia; FIM OK'
exit 0
