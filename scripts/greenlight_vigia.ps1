# Vigia passivo do Greenlight: descobre POR QUE ele fecha sozinho. So leitura, nao muda nada no PC nem no app.
# Grava em medicoes\greenlight_vigia_<data>.txt:
#  - cada processo do Greenlight (janela principal, tela, GPU, rede) que abre e fecha, com o codigo de saida;
#  - se a janela foi fechada de forma normal (o app salva window-state na hora) ou se o app morreu;
#  - memoria do PC na hora, avisos de DNS e de pouca memoria dos ultimos minutos;
#  - se aberto pelo atalho "medir mouse" (porta 9333): erros da tela e quando ela trocou de pagina (cdp_vigia.py).
# Custo: Get-Process a cada 2 s; consulta WMI so quando nasce um processo novo.
# Uso: greenlight_vigia.ps1 [-Horas 8]
param([double]$Horas = 8)
$ErrorActionPreference = 'Continue'
$ts = Get-Date -Format 'yyyyMMdd_HHmmss'
$arq = "C:\OtimizacaoPC\medicoes\greenlight_vigia_$ts.txt"
$cdpArq = "C:\OtimizacaoPC\medicoes\greenlight_vigia_${ts}_tela.txt"
$estado = "$env:APPDATA\greenlight-desktop\window-state-v2-main.json"
function Log($m) { $l = (Get-Date -Format 'dd/MM HH:mm:ss ') + $m; Add-Content -Path $arq -Value $l -Encoding UTF8; $l }
function Significado([long]$c) {
    $u = [uint32]($c -band 0xFFFFFFFFL)
    switch ($u) {
        0 { 'saida normal (fechado pelo app ou pela pessoa)' }
        1 { 'encerrado a forca (taskkill/gerenciador) ou erro generico' }
        0xC0000005 { 'TRAVOU: acesso invalido a memoria' }
        0xE0000008 { 'TRAVOU: FALTA DE MEMORIA' }
        0xC0000409 { 'TRAVOU: verificacao interna do Chromium falhou' }
        0x80000003 { 'TRAVOU: erro fatal do Chromium (ex.: GPU inutilizavel)' }
        0xC000001D { 'TRAVOU: instrucao invalida' }
        0xC00000FD { 'TRAVOU: estouro de pilha' }
        0xC0000142 { 'falhou ao iniciar (DLL)' }
        0x40010004 { 'encerrado pelo sistema/depurador' }
        0xC000013A { 'fechado por Ctrl+C / logoff' }
        default { 'codigo desconhecido' }
    }
}
$fim = (Get-Date).AddHours($Horas)
Log "vigia do Greenlight iniciado por $Horas h | log da tela: $cdpArq" | Out-Null
$vistos = @{}      # PID -> objeto com Process, Tipo, Inicio
$principal = $null
$cdp = $null
while ((Get-Date) -lt $fim) {
    $agora = @(Get-Process -Name Greenlight -ErrorAction SilentlyContinue)
    foreach ($p in $agora) {
        if ($vistos.ContainsKey($p.Id)) { continue }
        try { [void]$p.Handle } catch { }   # segura o processo para ler o codigo de saida depois
        $cl = (Get-CimInstance Win32_Process -Filter "ProcessId=$($p.Id)" -ErrorAction SilentlyContinue).CommandLine
        $tipo = if ($cl -match '--type=([\w-]+)') { $matches[1] } else { 'PRINCIPAL' }
        if ($tipo -eq 'utility' -and $cl -match '--utility-sub-type=([\w.]+)') { $tipo = 'utility:' + ($matches[1] -replace '^.*\.', '') }
        $vistos[$p.Id] = [pscustomobject]@{ P = $p; Tipo = $tipo; Inicio = Get-Date }
        if ($tipo -eq 'PRINCIPAL') {
            $principal = $p.Id
            $porta = $cl -match 'remote-debugging-port=9333'
            $exe = try { $p.Path } catch { '?' }
            Log "ABRIU Greenlight (pid $($p.Id)) $exe | porta 9333: $porta" | Out-Null
            if ($porta -and -not ($cdp -and -not $cdp.HasExited)) {
                $cdp = Start-Process python.exe -ArgumentList @('-I', '"C:\OtimizacaoPC\scripts\cdp_vigia.py"', '9333', "`"$cdpArq`"") -WindowStyle Hidden -PassThru
            }
        } else { Log "  + processo $tipo (pid $($p.Id))" | Out-Null }
    }
    foreach ($id in @($vistos.Keys)) {
        $v = $vistos[$id]
        if (-not $v.P.HasExited) { continue }
        $cod = try { $v.P.ExitCode } catch { $null }
        $dur = [int]((Get-Date) - $v.Inicio).TotalMinutes
        $txt = if ($null -eq $cod) { 'codigo nao lido' } else { '0x{0:X8} = {1}' -f ([uint32]($cod -band 0xFFFFFFFFL)), (Significado $cod) }
        if ($v.Tipo -eq 'PRINCIPAL') {
            $hora = Get-Date
            $ws = Get-Item $estado -ErrorAction SilentlyContinue
            $normal = $ws -and ($hora - $ws.LastWriteTime).TotalSeconds -lt 30
            Log "FECHOU Greenlight (pid $id) depois de $dur min | $txt" | Out-Null
            Log ("  janela: " + $(if ($normal) { "fechada do jeito normal (estado salvo as $($ws.LastWriteTime.ToString('HH:mm:ss'))): alguem/algo mandou fechar" } else { 'NAO salvou o estado: o app morreu sem fechar a janela' })) | Out-Null
            $os = Get-CimInstance Win32_OperatingSystem
            Log ('  memoria: commit {0:N1} de {1:N1} GB | RAM livre {2:N1} GB' -f (($os.TotalVirtualMemorySize - $os.FreeVirtualMemory)/1MB), ($os.TotalVirtualMemorySize/1MB), ($os.FreePhysicalMemory/1MB)) | Out-Null
            $ini = $hora.AddMinutes(-10)
            $ev = @(Get-WinEvent -FilterHashtable @{ LogName = 'System'; StartTime = $ini } -ErrorAction SilentlyContinue | Where-Object { $_.Id -in 1014, 2004, 41, 4231, 7024 -or $_.ProviderName -match 'Display|amdkmdag|Resource-Exhaustion' })
            $ev += @(Get-WinEvent -FilterHashtable @{ LogName = 'Application'; StartTime = $ini; Id = 1000, 1001, 1002 } -ErrorAction SilentlyContinue)
            if ($ev.Count) { foreach ($e in $ev | Sort-Object TimeCreated) { $m = ($e.Message -replace '\s+', ' '); Log ('  evento {0:HH:mm:ss} {1} {2}: {3}' -f $e.TimeCreated, $e.ProviderName, $e.Id, $m.Substring(0, [math]::Min(200, $m.Length))) | Out-Null } }
            else { Log '  nenhum evento de DNS, video, memoria ou travamento nos 10 min anteriores' | Out-Null }
            $principal = $null
        } else { Log "  - processo $($v.Tipo) (pid $id) saiu depois de $dur min | $txt" | Out-Null }
        $vistos.Remove($id)
    }
    Start-Sleep -Seconds 2
}
Log 'vigia terminou (fim do tempo)' | Out-Null
'FIM OK'
