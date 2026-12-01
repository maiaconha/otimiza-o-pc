# Desfaz geral_aplicar.ps1 a partir da pasta de backup. Rodar elevado.
param([Parameter(Mandatory = $true)][string]$Pasta)
$ErrorActionPreference = 'Stop'
Start-Transcript -Path "C:\OtimizacaoPC\logs\geral_reverter_$(Get-Date -Format yyyyMMdd_HHmmss).log" | Out-Null
try {
  $est = Get-Content "$Pasta\estado_antes.json" -Raw | ConvertFrom-Json
  $ErrorActionPreference = 'Continue'
  powercfg /import "$Pasta\plano_anterior.pow" $est.PlanoAntes 2>$null | Out-Null
  powercfg /setactive $est.PlanoAntes
  foreach ($r in 'startupapproved_hklm', 'crashcontrol', 'maintenance', 'personalize') { if (Test-Path "$Pasta\$r.reg") { reg import "$Pasta\$r.reg" 2>$null; Write-Output "reg $r importado: $LASTEXITCODE" } }
  $ErrorActionPreference = 'Stop'
  Set-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management' -Name PagingFiles -Value @("C:\pagefile.sys $($est.PaginacaoInicial) $($est.PaginacaoMaxima)") -Type MultiString
  Write-Output "Paginacao de volta para $($est.PaginacaoInicial)/$($est.PaginacaoMaxima) MB (reinicie)."
  if ($est.UEPInstalado) { Write-Output 'AMD User Experience Program: reinstale pelo instalador do AMD Software se quiser (opcional).' }
  Write-Output 'A limpeza do DISM nao tem volta (so remove versoes antigas de componentes ja substituidas).'
  Write-Output 'FIM OK'
} catch { Write-Output "ERRO: $($_.Exception.Message)"; Write-Output 'FIM ERRO' } finally { Stop-Transcript | Out-Null }
