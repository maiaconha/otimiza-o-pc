# Backup de todas as otimizacoes (Fortnite, Greenlight, Windows, Adrenalin, scripts, historico). So LE e COPIA: nada no sistema muda.
# Gera em -Destino: otimizacoes_PC_<data>.zip + "COMO RESTAURAR AS OTIMIZACOES.txt". Sem logins, tokens ou senhas.
# Confere o zip no fim: cada arquivo e relido e o SHA-256 comparado com o original.
param([string]$Destino = "D:\Dropbox\BACKUP otimizacoes PC $(Get-Date -Format 'yyyy-MM-dd')")
$ErrorActionPreference = 'Stop'
$ts = Get-Date -Format 'yyyyMMdd_HHmmss'
$logNome = "backup_otimizacoes_$ts.log"
Start-Transcript -Path "C:\OtimizacaoPC\logs\$logNome" -Force | Out-Null
try {
    $proj = 'C:\OtimizacaoPC'
    $estado = "$proj\backups\estado_atual_$ts"
    New-Item -ItemType Directory -Force $estado, $Destino, "$estado\fortnite", "$estado\greenlight\atalhos", "$estado\amd", "$estado\claude_memoria", "$estado\registro" | Out-Null
    function CopiarCompartilhado($de, $para) {   # copia mesmo com o arquivo aberto por outro programa
        $i = [IO.File]::Open($de, 'Open', 'Read', 'ReadWrite'); try { $o = [IO.File]::Create($para); try { $i.CopyTo($o) } finally { $o.Close() } } finally { $i.Close() }
        (Get-Item -LiteralPath $para).LastWriteTime = (Get-Item -LiteralPath $de).LastWriteTime
    }

    Write-Output '== 1) Estado atual (so leitura) =='
    $ErrorActionPreference = 'Continue'   # no PS 5.1, programa nativo que escreve no stderr (ex.: reg.exe com chave inexistente) vira excecao com 'Stop', mesmo com 2>$null
    $chaves = [ordered]@{
        'GameConfigStore'        = 'HKCU\System\GameConfigStore'
        'GameBar'                = 'HKCU\Software\Microsoft\GameBar'
        'GameDVR'                = 'HKCU\Software\Microsoft\Windows\CurrentVersion\GameDVR'
        'GPU_por_app'            = 'HKCU\Software\Microsoft\DirectX\UserGpuPreferences'
        'Inicializacao_aprovada' = 'HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved'
        'Run_usuario'            = 'HKCU\Software\Microsoft\Windows\CurrentVersion\Run'
        'Run_maquina'            = 'HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Run'
        'Memoria_paginacao'      = 'HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management'
        'PriorityControl'        = 'HKLM\SYSTEM\CurrentControlSet\Control\PriorityControl'
        'Multimedia_SystemProfile' = 'HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile'
        'GraphicsDrivers'        = 'HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers'
        'AMD_usuario'            = 'HKCU\Software\AMD'
        'AMD_driver_UMD'         = 'HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}\0000\UMD'
        'W32Time'                = 'HKLM\SYSTEM\CurrentControlSet\Services\W32Time\Parameters'
        'StartAllBack'           = 'HKCU\Software\StartIsBack'
    }
    foreach ($n in $chaves.Keys) {
        & reg.exe export $chaves[$n] "$estado\registro\$n.reg" /y 2>$null | Out-Null
        if ($LASTEXITCODE -ne 0) { Write-Output "  registro: nao existe ou sem acesso: $($chaves[$n])" }
    }
    $g = [regex]::Match((& powercfg.exe /getactivescheme | Out-String), '[0-9a-fA-F-]{36}').Value
    & powercfg.exe /list | Out-File "$estado\plano_energia_lista.txt" -Encoding utf8
    & powercfg.exe /query $g | Out-File "$estado\plano_energia_ativo.txt" -Encoding utf8
    & powercfg.exe /export "$estado\plano_energia_ativo.pow" $g 2>$null | Out-Null
    if ($LASTEXITCODE -ne 0) { Write-Output '  powercfg /export falhou (o .txt do plano ficou salvo)' }
    Get-Service | ForEach-Object { $st = try { $_.StartType } catch { '?' }; [pscustomobject]@{ Nome = $_.Name; Exibicao = $_.DisplayName; Estado = $_.Status; Inicio = $st } } |
        Export-Csv "$estado\servicos.csv" -NoTypeInformation -Encoding UTF8
    & schtasks.exe /query /fo csv /v 2>$null | Out-File "$estado\tarefas_agendadas.csv" -Encoding utf8
    $un = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*', 'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*', 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*'
    Get-ItemProperty $un -ErrorAction SilentlyContinue | Where-Object DisplayName | Select-Object DisplayName, DisplayVersion, Publisher, InstallLocation |
        Sort-Object DisplayName | Export-Csv "$estado\programas_instalados.csv" -NoTypeInformation -Encoding UTF8
    Get-AppxPackage | Select-Object Name, Version, Publisher | Sort-Object Name | Export-Csv "$estado\apps_loja.csv" -NoTypeInformation -Encoding UTF8
    try { & winget.exe export -o "$estado\winget_export.json" --accept-source-agreements --disable-interactivity 2>$null | Out-Null } catch { Write-Output "  winget export falhou: $($_.Exception.Message)" }
    if (-not (Test-Path "$estado\winget_export.json")) { Write-Output '  winget_export.json nao foi gerado (a lista em programas_instalados.csv ficou)' }
    & pnputil.exe /enum-drivers | Out-File "$estado\drivers.txt" -Encoding utf8
    $cv = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion'
    $gpu = Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}\0000' -ErrorAction SilentlyContinue
    @(
        "Windows: $($cv.ProductName) $($cv.DisplayVersion) build $($cv.CurrentBuild).$($cv.UBR)"
        "CPU: $((Get-ItemProperty 'HKLM:\HARDWARE\DESCRIPTION\System\CentralProcessor\0').ProcessorNameString)"
        "GPU: $($gpu.DriverDesc) driver $($gpu.DriverVersion)"
        "RAM visivel: $(try { [math]::Round((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory / 1GB, 1) } catch { '?' }) GB"
    ) | Out-File "$estado\sistema.txt" -Encoding utf8 -ErrorAction SilentlyContinue
    Get-ChildItem "$env:APPDATA\Microsoft\Windows\Start Menu\Programs\Startup", "$env:ProgramData\Microsoft\Windows\Start Menu\Programs\Startup" -ErrorAction SilentlyContinue |
        Select-Object FullName | Export-Csv "$estado\pasta_inicializar.csv" -NoTypeInformation -Encoding UTF8

    # Fortnite (so a configuracao do usuario; arquivos do jogo nao sao tocados)
    $fn = "$env:LOCALAPPDATA\FortniteGame\Saved\Config"
    foreach ($f in "$fn\WindowsClient\GameUserSettings.ini", "$fn\ClientSettings.Sav") { if (Test-Path -LiteralPath $f) { CopiarCompartilhado $f "$estado\fortnite\$(Split-Path $f -Leaf)" } else { Write-Output "  Fortnite: nao achei $f" } }
    # Greenlight: configuracao SEM a parte "user" (login/tokens) + atalhos
    $gc = "$env:APPDATA\greenlight-desktop\config.json"
    if (Test-Path $gc) {
        $j = Get-Content $gc -Raw | ConvertFrom-Json; $j.PSObject.Properties.Remove('user')
        if (($j | ConvertTo-Json -Depth 10) -match '(?i)token|refresh|access_?key|xbl3') { throw 'config do Greenlight ainda parece ter login; parei sem gravar' }
        [IO.File]::WriteAllText("$estado\greenlight\config_sem_login.json", ($j | ConvertTo-Json -Depth 10), (New-Object Text.UTF8Encoding $false))
    }
    Get-ChildItem "$env:USERPROFILE\OneDrive\Desktop", "$env:USERPROFILE\Desktop", "$env:APPDATA\Microsoft\Windows\Start Menu", "$env:ProgramData\Microsoft\Windows\Start Menu" -Recurse -Filter *.lnk -ErrorAction SilentlyContinue |
        Where-Object Name -match 'Greenlight|XFly|XJAUS|OpenXCloud' | ForEach-Object { Copy-Item -LiteralPath $_.FullName "$estado\greenlight\atalhos\" -Force }
    # Adrenalin (referencia) e memoria do Claude
    foreach ($f in 'cmdb.blb', 'gmdb.blb') { $p = "$env:LOCALAPPDATA\AMD\CN\$f"; if (Test-Path $p) { CopiarCompartilhado $p "$estado\amd\$f" } }
    Copy-Item 'C:\Users\Admin\.claude\projects\C--OtimizacaoPC\memory\*' "$estado\claude_memoria\" -Force
    Copy-Item "$proj\COMO RESTAURAR AS OTIMIZACOES.txt" $estado -Force

    $ErrorActionPreference = 'Stop'
    Write-Output '== 2) Montando o zip =='
    Add-Type -AssemblyName System.IO.Compression, System.IO.Compression.FileSystem
    $fontes = @(
        @{ Raiz = $proj; Prefixo = 'projeto'; Fora = '\\backups\\dropbox_permissoes_[^\\]*\.acl$|\\backups\\greenlight\\app\.asar\.(suave|suave2|suave[3-8]hq)$|\\backups\\xbox_reset\\|\\backups\\opera\\|\\backups\\estado_atual_|' + [regex]::Escape($logNome) + '$' }
        @{ Raiz = $estado; Prefixo = 'estado_atual'; Fora = '^$' }
        @{ Raiz = 'C:\Dev\openxcloud-0.1.1'; Prefixo = 'openxcloud\codigo'; Fora = '\\target\\|\\\.git\\' }
    )
    $lista = New-Object System.Collections.Generic.List[object]; $pulados = New-Object System.Collections.Generic.List[string]
    foreach ($s in $fontes) {
        if (-not (Test-Path -LiteralPath $s.Raiz)) { Write-Output "  nao existe: $($s.Raiz)"; continue }
        Get-ChildItem -LiteralPath $s.Raiz -Recurse -File -Force -ErrorAction SilentlyContinue | ForEach-Object {
            if ($_.FullName -match $s.Fora) { $pulados.Add($_.FullName); return }
            if ($_.FullName.Length -gt 259) { $pulados.Add("CAMINHO LONGO: $($_.FullName)"); return }
            $lista.Add([pscustomobject]@{ Arq = $_.FullName; Nome = (($s.Prefixo + $_.FullName.Substring($s.Raiz.Length)) -replace '\\', '/'); Quando = $_.LastWriteTime })
        }
    }
    foreach ($f in 'C:\Dev\build_openxcloud.cmd', "$proj\COMO RESTAURAR AS OTIMIZACOES.txt") { if (Test-Path $f) { $lista.Add([pscustomobject]@{ Arq = $f; Nome = ($(if ($f -like 'C:\Dev\*') { 'openxcloud/' } else { '' }) + (Split-Path $f -Leaf)); Quando = (Get-Item $f).LastWriteTime }) } }
    Write-Output ("  {0} arquivos, {1:N1} MB antes de comprimir; {2} deixados de fora de proposito" -f $lista.Count, (($lista | ForEach-Object { (Get-Item -LiteralPath $_.Arq).Length } | Measure-Object -Sum).Sum / 1MB), $pulados.Count)

    $zip = Join-Path $Destino "otimizacoes_PC_$(Get-Date -Format 'yyyy-MM-dd').zip"
    if (Test-Path -LiteralPath $zip) { throw "Ja existe $zip; parei para nao sobrescrever." }
    $hashes = @{}; $falhas = New-Object System.Collections.Generic.List[string]
    $fs = [IO.File]::Open($zip, 'CreateNew'); $za = New-Object IO.Compression.ZipArchive($fs, [IO.Compression.ZipArchiveMode]::Create)
    try {
        foreach ($it in $lista) {
            try {
                $in = [IO.File]::Open($it.Arq, 'Open', 'Read', 'ReadWrite')
                try {
                    $e = $za.CreateEntry($it.Nome, [IO.Compression.CompressionLevel]::Optimal); $e.LastWriteTime = $it.Quando
                    $sha = [Security.Cryptography.SHA256]::Create(); $out = $e.Open()
                    try { $buf = New-Object byte[] 1048576; while (($n = $in.Read($buf, 0, $buf.Length)) -gt 0) { [void]$sha.TransformBlock($buf, 0, $n, $null, 0); $out.Write($buf, 0, $n) }; [void]$sha.TransformFinalBlock($buf, 0, 0) } finally { $out.Close() }
                    $hashes[$it.Nome] = [BitConverter]::ToString($sha.Hash)
                } finally { $in.Close() }
            } catch { $falhas.Add("$($it.Arq): $($_.Exception.Message)") }
        }
    } finally { $za.Dispose(); $fs.Close() }

    Write-Output '== 3) Conferindo o zip (SHA-256 de cada arquivo) =='
    $za = [IO.Compression.ZipFile]::OpenRead($zip); $ok = 0; $ruins = 0
    try {
        foreach ($e in $za.Entries) {
            $st = $e.Open(); try { $h = [BitConverter]::ToString([Security.Cryptography.SHA256]::Create().ComputeHash($st)) } finally { $st.Close() }
            if ($hashes[$e.FullName] -eq $h) { $ok++ } else { $ruins++; Write-Output "  DIFERENTE: $($e.FullName)" }
        }
        $total = $za.Entries.Count
    } finally { $za.Dispose() }
    Copy-Item "$proj\COMO RESTAURAR AS OTIMIZACOES.txt" $Destino -Force
    Write-Output ("  zip: {0} ({1:N1} MB) | arquivos no zip: {2} | conferidos iguais: {3} | diferentes: {4} | nao copiados (erro): {5}" -f $zip, ((Get-Item -LiteralPath $zip).Length / 1MB), $total, $ok, $ruins, $falhas.Count)
    $falhas | ForEach-Object { "  nao copiado: $_" }
    Write-Output '  Deixados de fora de proposito (logins, credenciais, ACL do Dropbox, versoes intermediarias do Greenlight):'
    $pulados | ForEach-Object { "    $_" }
    if ($ruins -gt 0 -or $total -ne $hashes.Count) { throw 'o zip nao bateu com os originais' }
    Write-Output 'FIM OK'
} catch {
    Write-Output "ERRO: $($_.Exception.Message)"
    Write-Output 'FIM ERRO'
} finally { Stop-Transcript | Out-Null }
