# Abre o eglantine (build de teste, D:\emuladores sw2\eglantine tester builds) e mostra o log dele ao vivo neste terminal.
# O eglantine.exe e um app de janela (nao escreve no console), entao o "texto do terminal" vem do user\log\eden_log.txt.
# Uso: & 'C:\OtimizacaoPC\scripts\rodar_eglantine.ps1' [argumentos para o eglantine, ex.: -g "D:\caminho\jogo.nsp"]
# Ctrl+C para de seguir o log; o emulador continua aberto.
$pasta = 'D:\emuladores sw2\eglantine tester builds'
$exe = Join-Path $pasta 'eglantine.exe'
$log = Join-Path $pasta 'user\log\eden_log.txt'
$inicio = Get-Date
$sp = @{ FilePath = $exe; WorkingDirectory = $pasta; PassThru = $true }
if ($args.Count -gt 0) { $sp.ArgumentList = $args }
$p = Start-Process @sp
Write-Host "eglantine iniciado (PID $($p.Id)). Log ao vivo de: $log" -ForegroundColor Cyan
for ($i = 0; $i -lt 40; $i++) {
    if ((Test-Path -LiteralPath $log) -and (Get-Item -LiteralPath $log).LastWriteTime -ge $inicio) { break }
    Start-Sleep -Milliseconds 250
}
$pos = 0L
while ($true) {
    if (Test-Path -LiteralPath $log) {
        try {
            $fs = [IO.File]::Open($log, 'Open', 'Read', 'ReadWrite, Delete')
            if ($fs.Length -lt $pos) { $pos = 0L; Write-Host '--- log reiniciado ---' -ForegroundColor DarkGray }
            [void]$fs.Seek($pos, 'Begin')
            $sr = New-Object IO.StreamReader($fs)
            $novo = $sr.ReadToEnd(); $pos = $fs.Position
            $sr.Dispose()
            if ($novo) {
                foreach ($l in ($novo -split "`r?`n")) {
                    if (-not $l) { continue }
                    $cor = if ($l -match '<(Critical|Error)>') { 'Red' } elseif ($l -match '<Warning>') { 'Yellow' } else { 'Gray' }
                    Write-Host $l -ForegroundColor $cor
                }
            }
        } catch { }
    }
    if ($p.HasExited) { Write-Host ("eglantine fechou (codigo de saida {0}, 0x{0:X8})." -f $p.ExitCode) -ForegroundColor Cyan; break }
    Start-Sleep -Milliseconds 300
}
