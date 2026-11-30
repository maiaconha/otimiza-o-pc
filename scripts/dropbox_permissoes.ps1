# Corrige as permissoes do D:\Dropbox (o que a janela "Fornecer permissao ao Dropbox" tenta fazer e falha):
# 1) salva as permissoes atuais (icacls /save) para poder desfazer
# 2) passa o dono de tudo para o usuario Admin (havia pastas em nome de usuarios de Windows antigos)
# 3) da Controle Total ao Admin, herdavel
# Nao toca em nada fora do D:\Dropbox. Mudar permissao nao baixa arquivos "so online".
# Desfazer: icacls D:\ /restore "<arquivo .acl salvo>" /C   (como administrador)
param([switch]$DryRun)
$ts = Get-Date -Format 'yyyyMMdd_HHmmss'
Start-Transcript -Path "C:\OtimizacaoPC\logs\dropbox_permissoes_$ts.log" -Force | Out-Null
$alvo = 'D:\Dropbox'; $usuario = "$env:COMPUTERNAME\Admin"
$bkp = "C:\OtimizacaoPC\backups\dropbox_permissoes_$ts.acl"
$admin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
"Modo: " + $(if ($DryRun) { 'SIMULACAO' } else { 'APLICAR' }) + " | administrador: $admin | usuario: $usuario"
if ($DryRun) { "Faria: icacls `"$alvo`" /save `"$bkp`" /T /C"; "Faria: icacls `"$alvo`" /setowner $usuario /T /C"; "Faria: icacls `"$alvo`" /grant ${usuario}:(OI)(CI)F /T /C"; "FIM OK"; Stop-Transcript | Out-Null; return }
if (-not $admin) { "Precisa rodar como administrador."; "FIM ERRO"; Stop-Transcript | Out-Null; exit 1 }
$t0 = Get-Date
"1/3 salvando permissoes atuais em $bkp ..."
& icacls.exe $alvo /save $bkp /T /C /Q 2>$null | Out-Null; $e1 = $LASTEXITCODE
"   codigo $e1, arquivo {0:N1} MB" -f ((Get-Item -LiteralPath $bkp -ErrorAction SilentlyContinue).Length / 1MB)
if (-not (Test-Path -LiteralPath $bkp)) { "Backup das permissoes nao foi criado. Parei sem mudar nada."; "FIM ERRO"; Stop-Transcript | Out-Null; exit 1 }
"2/3 passando o dono para $usuario ..."
& icacls.exe $alvo /setowner $usuario /T /C /Q 2>&1 | Select-String -NotMatch '^Successfully|^Processado|com.xito' | Select-Object -First 20 | ForEach-Object { "   $_" }
$e2 = $LASTEXITCODE; "   codigo $e2"
"3/3 dando Controle Total a $usuario ..."
& icacls.exe $alvo /grant "${usuario}:(OI)(CI)F" /T /C /Q 2>&1 | Select-String -NotMatch '^Successfully|^Processado|com.xito' | Select-Object -First 20 | ForEach-Object { "   $_" }
$e3 = $LASTEXITCODE; "   codigo $e3"
"Tempo: {0:N0} min" -f ((Get-Date) - $t0).TotalMinutes
"`nFIM " + $(if ($e2 -eq 0 -and $e3 -eq 0) { 'OK' } else { 'ERRO (alguns itens falharam; veja acima)' })
Stop-Transcript | Out-Null
