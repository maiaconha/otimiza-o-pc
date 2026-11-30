# hdd_smart_leitura.ps1 - SO LEITURA (precisa de admin so para ler o SMART pelo driver do Windows).
# Le os atributos SMART de todos os discos via WMI root\wmi (MSStorageDriver_FailurePredictData/Thresholds/Status).
# Nao grava nada no disco testado, nao roda teste SMART, nao baixa nada.
# Uso (a pessoa roda e clica Sim no UAC):
#   Start-Process powershell.exe -Verb RunAs -ArgumentList '-NoProfile -ExecutionPolicy Bypass -File "C:\OtimizacaoPC\scripts\hdd_smart_leitura.ps1"'
$ErrorActionPreference = 'Continue'
$ts = Get-Date -Format 'yyyyMMdd_HHmmss'
$saida = 'C:\OtimizacaoPC\medicoes\hdd'
New-Item -ItemType Directory -Force $saida | Out-Null
Start-Transcript -Path "C:\OtimizacaoPC\logs\hdd_smart_leitura_$ts.log" | Out-Null
$ok = $true
try {
    $nomes = @{ 1='Erros de leitura (taxa)'; 3='Tempo para girar'; 4='Liga/desliga do motor'; 5='Setores REALOCADOS'
        7='Erros de posicionamento'; 9='Horas ligado'; 10='Tentativas de girar'; 12='Vezes ligado'; 183='Erros SATA downshift'
        184='Erros ponta a ponta'; 187='Erros incorrigiveis informados'; 188='Comandos com timeout'; 189='Escrita com cabeca alta'
        190='Temperatura do ar'; 191='Choques'; 192='Desligamentos bruscos'; 193='Ciclos da cabeca'; 194='Temperatura'
        195='ECC corrigidos'; 196='Eventos de realocacao'; 197='Setores PENDENTES'; 198='Setores INCORRIGIVEIS (offline)'
        199='Erros CRC do cabo SATA'; 200='Erros de escrita'; 240='Horas da cabeca voando'; 241='Total gravado (LBAs)'; 242='Total lido (LBAs)' }

    $discos = @(Get-CimInstance Win32_DiskDrive)
    $dados  = @(Get-CimInstance -Namespace root\wmi -ClassName MSStorageDriver_FailurePredictData -ErrorAction Stop)
    $limites = @(Get-CimInstance -Namespace root\wmi -ClassName MSStorageDriver_FailurePredictThresholds -ErrorAction SilentlyContinue)
    $status = @(Get-CimInstance -Namespace root\wmi -ClassName MSStorageDriver_FailurePredictStatus -ErrorAction SilentlyContinue)
    Write-Host ("Discos: {0}; com dados SMART: {1}" -f $discos.Count, $dados.Count)

    $tabela = New-Object System.Collections.Generic.List[object]
    foreach ($d in $dados) {
        $inst = $d.InstanceName
        $v = [byte[]]$d.VendorSpecific
        $lim = ($limites | Where-Object InstanceName -eq $inst | Select-Object -First 1)
        $lv = if ($lim) { [byte[]]$lim.VendorSpecific } else { $null }
        $st = ($status | Where-Object InstanceName -eq $inst | Select-Object -First 1)
        Write-Host ''
        Write-Host "=== $inst"
        if ($st) { Write-Host ("PrevisaoDeFalha={0}  Motivo={1}" -f $st.PredictFailure, $st.Reason) }
        for ($i = 2; $i + 12 -le 362; $i += 12) {
            $id = $v[$i]; if ($id -eq 0) { continue }
            $atual = $v[$i+3]; $pior = $v[$i+4]
            $raw = [double]0; for ($k = 5; $k -ge 0; $k--) { $raw = $raw * 256 + $v[$i+5+$k] }
            $limite = $null
            if ($lv) { for ($j = 2; $j + 12 -le 362; $j += 12) { if ($lv[$j] -eq $id) { $limite = $lv[$j+1]; break } } }
            $bruto = $raw
            if ($id -eq 194 -or $id -eq 190) { $bruto = $v[$i+5] }   # temperatura: so o 1o byte e graus
            $o = [pscustomobject]@{ Disco=$inst; ID=$id; Nome=$(if($nomes.ContainsKey([int]$id)){$nomes[[int]$id]}else{'?'})
                    Atual=$atual; Pior=$pior; Limite=$limite; Bruto=$bruto
                    Alerta=$(if($limite -and $limite -gt 0 -and $atual -le $limite){'ABAIXO DO LIMITE'}else{''}) }
            $tabela.Add($o)
            Write-Host ("{0,3} {1,-34} atual {2,3} pior {3,3} limite {4,3}  bruto {5,14} {6}" -f $o.ID,$o.Nome,$o.Atual,$o.Pior,$o.Limite,$o.Bruto,$o.Alerta)
        }
    }
    $csv = Join-Path $saida "smart_$ts.csv"
    $tabela | Export-Csv $csv -NoTypeInformation -Encoding UTF8
    Write-Host ''
    Write-Host "CSV: $csv"
    Write-Host 'Referencia 09/11 (HWiNFO, HD): 197 pendentes = 13, 198 incorrigiveis = 13, 52-59 C.'
} catch {
    $ok = $false
    Write-Host "Erro: $($_.Exception.Message)"
}
if ($ok) { Write-Host 'FIM OK' } else { Write-Host 'FIM ERRO' }
Stop-Transcript | Out-Null
