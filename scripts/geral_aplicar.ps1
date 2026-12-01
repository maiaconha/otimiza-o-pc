# Otimizacao geral do PC (01/12/2026). Rodar elevado:
#   Start-Process powershell.exe -Verb RunAs -ArgumentList '-NoProfile -ExecutionPolicy Bypass -File "C:\OtimizacaoPC\scripts\geral_aplicar.ps1"'
# -DryRun so mostra o que faria (nao precisa de admin). Reverter: geral_reverter.ps1 -Pasta <pasta de backup>.
param([switch]$DryRun)
$ErrorActionPreference = 'Stop'
$carimbo = Get-Date -Format yyyyMMdd_HHmmss
$modo = if ($DryRun) { 'SIMULACAO' } else { 'APLICAR' }
$logArq = "C:\OtimizacaoPC\logs\geral_aplicar_${modo}_$carimbo.log"
Start-Transcript -Path $logArq | Out-Null
$bkPasta = "C:\OtimizacaoPC\backups\geral_$carimbo"
$planoBalanced = '381b4222-f694-41f0-9685-ff5bb260df2e'
$uepGuid = '{685E8B18-6CAF-4055-BC14-5612925F045F}'

function Write-Passo([string]$t) { Write-Output "`n>> $t" }
function Invoke-Nativo([string]$exe, [string[]]$argumentos) {
  $ErrorActionPreference = 'Continue'
  $saida = & $exe @argumentos 2>&1 | ForEach-Object { "$_" }
  $codigo = $LASTEXITCODE
  $saida | Select-Object -Last 6 | ForEach-Object { Write-Host "   $_" }
  return $codigo
}

try {
  $admin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
  Write-Output "Modo: $modo | admin: $admin | backup: $bkPasta"
  if (-not $DryRun -and -not $admin) { throw 'Precisa rodar como administrador (UAC).' }

  # Dentro de pacote MSIX o HKCU e uma copia virtual: nao gravar registro nesse caso.
  Add-Type -Namespace Pkg -Name Api -MemberDefinition '[DllImport("kernel32.dll", CharSet=CharSet.Unicode)] public static extern int GetCurrentPackageFullName(ref int len, System.Text.StringBuilder name);'
  $tam = 0; $rc = [Pkg.Api]::GetCurrentPackageFullName([ref]$tam, $null)
  if ($rc -ne 15700) {
    if ($DryRun) { Write-Output "  aviso: simulacao rodando dentro de pacote MSIX (codigo $rc); a aplicacao real deve ser aberta com RunAs" }
    else { throw "Processo dentro de pacote MSIX (codigo $rc): abra pelo comando com RunAs, fora do app." }
  }

  # ---------- Estado antes ----------
  Write-Passo 'Estado antes'
  $planoAntes = ((powercfg /getactivescheme) -replace '.*GUID: ([0-9a-f-]{36}).*', '$1').Trim()
  $pfAntes = Get-CimInstance Win32_PageFileSetting | Where-Object Name -eq 'C:\pagefile.sys'
  $crashAntes = (Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\CrashControl').CrashDumpEnabled
  $manutAntes = (Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Schedule\Maintenance' -ErrorAction SilentlyContinue).MaintenanceDisabled
  $transpAntes = (Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize').EnableTransparency
  $mm = $null; try { $mm = Get-MMAgent -ErrorAction Stop } catch { }
  $uep = Test-Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\$uepGuid"
  Write-Output ("  plano {0}; paginacao {1}/{2} MB; CrashDump {3}; MaintenanceDisabled {4}; transparencia {5}; compressao de memoria {6}; UEP instalado {7}" -f $planoAntes, $pfAntes.InitialSize, $pfAntes.MaximumSize, $crashAntes, $manutAntes, $transpAntes, $(if ($mm) { $mm.MemoryCompression } else { '?' }), $uep)
  Write-Output ('  C: livre {0:N1} GB' -f ((New-Object IO.DriveInfo 'C').AvailableFreeSpace / 1GB))

  # ---------- Backup ----------
  Write-Passo 'Backup do estado anterior'
  if (-not $DryRun) {
    New-Item -ItemType Directory -Force -Path $bkPasta | Out-Null
    $ErrorActionPreference = 'Continue'
    powercfg /export "$bkPasta\plano_anterior.pow" $planoAntes 2>$null | Out-Null
    reg export 'HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run' "$bkPasta\startupapproved_hklm.reg" /y 2>$null | Out-Null
    reg export 'HKLM\SYSTEM\CurrentControlSet\Control\CrashControl' "$bkPasta\crashcontrol.reg" /y 2>$null | Out-Null
    reg export 'HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Schedule\Maintenance' "$bkPasta\maintenance.reg" /y 2>$null | Out-Null
    reg export 'HKCU\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize' "$bkPasta\personalize.reg" /y 2>$null | Out-Null
    reg export 'HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management' "$bkPasta\memory_management.reg" /y 2>$null | Out-Null
    $ErrorActionPreference = 'Stop'
    [pscustomobject]@{ PlanoAntes = $planoAntes; PaginacaoInicial = $pfAntes.InitialSize; PaginacaoMaxima = $pfAntes.MaximumSize; CrashDump = $crashAntes; MaintenanceDisabled = $manutAntes; Transparencia = $transpAntes; CompressaoMemoria = $(if ($mm) { $mm.MemoryCompression } else { $null }); UEPInstalado = $uep } | ConvertTo-Json | Set-Content "$bkPasta\estado_antes.json" -Encoding UTF8
    Write-Output "  feito: $((Get-ChildItem $bkPasta).Count) arquivos"
  } else { Write-Output "  (simulacao) exportaria plano, StartupApproved, CrashControl, Maintenance, Personalize e estado_antes.json" }

  # ---------- Ponto de restauracao ----------
  Write-Passo 'Ponto de restauracao'
  # Esta imagem do Windows veio SEM a Restauracao do Sistema (rstrui.exe e srcore.dll ausentes, conferido em 01/12).
  # No lugar: copia de sombra VSS do C: (retrato do disco, inclui o registro) + os backups por item acima.
  if (Test-Path "$env:windir\System32\srcore.dll") { Write-Output '  aviso: srcore.dll existe; mesmo assim usando VSS' }
  if (-not $DryRun) {
    $null = Invoke-Nativo 'vssadmin.exe' @('resize', 'shadowstorage', '/for=C:', '/on=C:', '/maxsize=5GB')
    $res = Invoke-CimMethod -ClassName Win32_ShadowCopy -MethodName Create -Arguments @{ Volume = 'C:\'; Context = 'ClientAccessible' }
    if ($res.ReturnValue -ne 0) { throw "Copia de sombra do C: falhou (codigo $($res.ReturnValue)): nada foi aplicado." }
    $sc = Get-CimInstance Win32_ShadowCopy | Where-Object ID -eq $res.ShadowID
    Write-Output "  copia de sombra criada: $($res.ShadowID) em $($sc.InstallDate) ($($sc.DeviceObject))"
    Set-Content "$bkPasta\copia_de_sombra.txt" "$($res.ShadowID) $($sc.DeviceObject)" -Encoding UTF8
  } else { Write-Output '  (simulacao) criaria copia de sombra VSS do C: (limite 5 GB); se falhar, aborta' }

  # ---------- 1. Plano de energia ----------
  Write-Passo "1. Plano de energia: $planoAntes -> Equilibrado do Windows (minimo 5%)"
  if (-not $DryRun) {
    $null = Invoke-Nativo 'powercfg.exe' @('/setactive', $planoBalanced)
    $null = Invoke-Nativo 'powercfg.exe' @('/setacvalueindex', $planoBalanced, 'SUB_PROCESSOR', 'PROCTHROTTLEMIN', '5')
    $null = Invoke-Nativo 'powercfg.exe' @('/setacvalueindex', $planoBalanced, 'SUB_PROCESSOR', 'PROCTHROTTLEMAX', '100')
    $null = Invoke-Nativo 'powercfg.exe' @('/setactive', $planoBalanced)
    Write-Output "  ativo agora: $((powercfg /getactivescheme) -join ' ')"
  }

  # ---------- 2. Espaco no SSD ----------
  Write-Passo "2a. Paginacao: inicial $($pfAntes.InitialSize) -> 16384 MB (maximo 65536 MB, cresce quando precisar). Vale depois de reiniciar."
  if (-not $DryRun) {
    # O WMI recusa maximo acima de 3x a RAM ("Value out of range"); o valor atual (64 GB) esta no registro, entao grava ali.
    Set-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management' -Name PagingFiles -Value @('C:\pagefile.sys 16384 65536') -Type MultiString
    $pfDepois = Get-CimInstance Win32_PageFileSetting | Where-Object Name -eq 'C:\pagefile.sys'
    Write-Output "  configurado: $($pfDepois.InitialSize)/$($pfDepois.MaximumSize) MB"
  }

  # ---------- 3. AMD User Experience Program ----------
  Write-Passo '3. Desinstalar AMD User Experience Program (telemetria, desinstalador oficial MSI)'
  if (-not $uep) { Write-Output '  ja nao esta instalado' }
  elseif (-not $DryRun) {
    $msiLog = "C:\OtimizacaoPC\logs\uep_desinstalar_$carimbo.log"
    $p = Start-Process msiexec.exe -ArgumentList "/x $uepGuid /qn /norestart /l*v `"$msiLog`"" -Wait -PassThru
    Write-Output "  msiexec saiu com $($p.ExitCode) (0 ou 3010 = ok); ainda instalado: $(Test-Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\$uepGuid")"
  }

  # ---------- 4. Inicializacao ----------
  Write-Passo '4. Inicializacao: desligar iTunesHelper (igual ao Gerenciador de Tarefas)'
  if (-not $DryRun) {
    $bytesDesligado = [byte[]](3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0)
    Set-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run' -Name 'iTunesHelper' -Value $bytesDesligado -Type Binary
    Write-Output '  feito'
  }

  # ---------- 5. Efeitos visuais ----------
  Write-Passo "5. Transparencia: $transpAntes -> 0 (animacoes ja estavam desligadas)"
  if (-not $DryRun) { Set-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize' -Name EnableTransparency -Value 0 -Type DWord; Write-Output '  feito' }

  # ---------- 6. Reaplicar o que a formatacao desfez ----------
  Write-Passo "6a. Despejo de memoria pequeno (diagnosticar travamentos): CrashDumpEnabled $crashAntes -> 3"
  if (-not $DryRun -and $crashAntes -ne 3) { Set-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\CrashControl' -Name CrashDumpEnabled -Value 3 -Type DWord; Write-Output '  feito' }
  Write-Passo "6b. Manutencao automatica (TRIM e limpeza agendados): MaintenanceDisabled $manutAntes -> 0"
  if (-not $DryRun -and $manutAntes -ne 0) { Set-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Schedule\Maintenance' -Name MaintenanceDisabled -Value 0 -Type DWord; Write-Output '  feito' }
  Write-Passo "6c. Compressao de memoria (ajuda com 12 GB): $(if ($mm) { $mm.MemoryCompression } else { 'nao lido' })"
  if (-not $DryRun -and $mm -and -not $mm.MemoryCompression) { Enable-MMAgent -MemoryCompression; Write-Output '  ligada (vale depois de reiniciar)' }

  # ---------- 7. Limpeza oficial de componentes ----------
  Write-Passo '7. DISM /StartComponentCleanup (oficial; pode levar 5-15 min; nao usa /ResetBase)'
  if (-not $DryRun) {
    $livreAntes = (New-Object IO.DriveInfo 'C').AvailableFreeSpace
    $codigo = Invoke-Nativo 'dism.exe' @('/Online', '/Cleanup-Image', '/StartComponentCleanup', '/NoRestart')
    Write-Output ('  DISM saiu com {0}; liberou {1:N2} GB' -f $codigo, (((New-Object IO.DriveInfo 'C').AvailableFreeSpace - $livreAntes) / 1GB))
  }

  Write-Output ("`nC: livre agora {0:N1} GB" -f ((New-Object IO.DriveInfo 'C').AvailableFreeSpace / 1GB))
  if (-not $DryRun) { Write-Output "Reverter: geral_reverter.ps1 -Pasta `"$bkPasta`". REINICIE o PC para a paginacao valer." }
  Write-Output 'FIM OK'
} catch {
  Write-Output "ERRO: $($_.Exception.Message)"
  Write-Output 'FIM ERRO'
} finally {
  Stop-Transcript | Out-Null
}
