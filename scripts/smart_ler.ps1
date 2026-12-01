# Le os valores SMART dos discos (so leitura). Rodar elevado. Grava em medicoes\smart_<data>.txt
$out = "C:\OtimizacaoPC\medicoes\smart_$(Get-Date -Format yyyyMMdd_HHmmss).txt"
$linhas = New-Object System.Collections.Generic.List[string]
try {
  $modelos = @{}; Get-CimInstance Win32_DiskDrive | ForEach-Object { $modelos[$_.PNPDeviceID] = $_.Model }
  $dados = Get-CimInstance -Namespace root\wmi -ClassName MSStorageDriver_FailurePredictData -ErrorAction Stop
  $status = @{}; Get-CimInstance -Namespace root\wmi -ClassName MSStorageDriver_FailurePredictStatus | ForEach-Object { $status[$_.InstanceName] = $_.PredictFailure }
  foreach ($x in $dados) {
    $nome = ($modelos.Keys | Where-Object { $x.InstanceName -like "*$($_.Split('\')[1])*" } | ForEach-Object { $modelos[$_] }) -join ''
    $linhas.Add("== $nome | $($x.InstanceName) | falha prevista: $($status[$x.InstanceName])")
    $v = $x.VendorSpecific
    for ($k = 2; $k -lt 362; $k += 12) {
      $id = $v[$k]; if ($id -eq 0) { continue }
      $raw = [BitConverter]::ToUInt32($v, $k + 5)
      $linhas.Add(('  atributo {0,3}: atual {1,3} pior {2,3} bruto {3}' -f $id, $v[$k + 3], $v[$k + 4], $raw))
    }
  }
  $linhas.Add('FIM OK')
} catch { $linhas.Add("ERRO: $($_.Exception.Message)"); $linhas.Add('FIM ERRO') }
[IO.File]::WriteAllLines($out, $linhas, (New-Object Text.UTF8Encoding $true))
