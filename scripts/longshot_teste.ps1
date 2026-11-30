# Liga um experimento do Longshot pelo arquivo oficial longshot_env.txt (lido pelo jogo ao abrir).
# Nao precisa de admin. Nao mexe em arquivos do jogo nem no registro.
# Uso:
#   powershell -NoProfile -ExecutionPolicy Bypass -File longshot_teste.ps1 -Teste E1 [-DryRun]
#   powershell -NoProfile -ExecutionPolicy Bypass -File longshot_teste.ps1 -Teste Reverter
# Testes:
#   E1  = warp do fallback em memoria compartilhada (conserto do PR #2158) + conferencia + log de compilacao
#   E1b = E1 sem a conferencia (para medir FPS)
#   E2  = E1b + matematica f16 trocada por f32 (RX_VK_NO_F16=1)
#   E3  = E1b + historico do TAAU limitado (RX_VK_TAAU_CLAMP=1)
#   E4  = E1b + tempo de GPU por passe (RX_VK_PASS_TIMING=1), so diagnostico
#   Reverter = apaga o longshot_env.txt (vai para a Lixeira); o jogo volta ao padrao
param(
    [Parameter(Mandatory = $true)][ValidateSet('E1', 'E1b', 'E2', 'E3', 'E4', 'E5', 'E6', 'FIX2520', 'FIXCACHE', 'FIXMEM', 'Reverter')][string]$Teste,
    [switch]$DryRun,
    [string]$Jogo = "$env:USERPROFILE\Games\Longshot\stable\v3.2.0"
)
$ErrorActionPreference = 'Stop'
$raiz = 'C:\OtimizacaoPC'
$stamp = Get-Date -Format 'yyyyMMdd_HHmmss'
Start-Transcript -Path "$raiz\logs\longshot_teste_${Teste}_$stamp.log" | Out-Null
try {
    $env_txt = Join-Path $Jogo 'longshot_env.txt'
    if (-not (Test-Path (Join-Path $Jogo 'bin\longshot.exe'))) { throw "Jogo nao encontrado em $Jogo" }
    if (Get-Process longshot -ErrorAction SilentlyContinue) { throw 'O Longshot esta aberto. Feche o jogo e rode de novo.' }

    $base = @(
        'RX_VK_MESH_SHARED_WARP=1',
        'RX_VK_COMPUTE_LOG_MS=1000'
    )
    # E1 refutado em 24/11 (0 diferencas) e trocar o warp refaz ~12 min de shaders: E2-E4 nao o ligam mais
    $log = @('RX_VK_COMPUTE_LOG_MS=1000')
    $linhas = switch ($Teste) {
        'E1'  { $base + 'RX_VK_MESH_SHARED_WARP_CHECK=1' }
        'E1b' { $base }
        'E2'  { $log + 'RX_VK_NO_F16=1' }
        'E3'  { $log + 'RX_VK_TAAU_CLAMP=1' }
        'E4'  { $log + 'RX_VK_PASS_TIMING=1' }
        'E5'  { $log + 'RX_VK_ASTC_BC7=1' }   # 24/11: VK_ERROR_DEVICE_LOST no RX 570 (como #717). Nao repetir.
        'E6'  { $log + 'RX_VK_FRAG_SHUFFLE_FALLBACK=0' + 'RX_VK_MESH_OPT=1' + 'RX_VK_NAN_BITS=0' }   # "como no Linux"
        # Correcao do issue #2520 (precisa do longshot_vk.dll com o patch, longshot_dev\2520): A/B 25/11 confirmou
        'FIX2520' { @('RX_VK_GCN_STRICT_CUBE=1') }
        # FIX2520 + o cache de pipelines regravado em jogo a partir de 1 MB de crescimento (16 deixava de fora os 3 pipelines de 5-8 min que terminam depois da 1a gravacao) (padrao 64; fechar a janela nao grava).
        # 25/11: no RX 570 os pipelines de compute do fallback (~40 MB) nunca passavam de 64 MB e eram recompilados a cada abertura.
        'FIXCACHE' { @('RX_VK_GCN_STRICT_CUBE=1', 'RX_VK_PLAY_SAVE_START_MB=1') }
        # FIXCACHE + compute do fallback sem o otimizador (patch #2520) e no maximo 3 compilacoes de compute ao mesmo tempo.
        # 26/11: 12 compilacoes paralelas com otimizador (uma de 978 s) levaram o Windows a 182 MB do limite de memoria e o
        # jogo travou ao carregar o save (AppHang 1002). No driver AMD do Windows o jogo nao limita essas compilacoes.
        'FIXMEM' { @('RX_VK_GCN_STRICT_CUBE=1', 'RX_VK_PLAY_SAVE_START_MB=1', 'RX_VK_GCN_FALLBACK_NOOPT=1', 'RX_VK_COMPUTE_AT_ONCE=3') }
        default { @() }
    }

    # 1) copia do arquivo anterior, se existir
    if (Test-Path $env_txt) {
        $bk = "$raiz\backups\longshot_env_$stamp.txt"
        Write-Output "Copia do longshot_env.txt atual -> $bk"
        if (-not $DryRun) { Copy-Item $env_txt $bk }
    }

    # 2) copia unica do cache de shaders antes do primeiro experimento (o E1 retraduz o fallback)
    $cache = Join-Path $Jogo 'cache'
    $cacheBk = "$raiz\backups\longshot_cache_ANTES"
    if ($Teste -ne 'Reverter' -and -not (Test-Path $cacheBk)) {
        $mb = [Math]::Round(((Get-ChildItem $cache -Recurse -File | Measure-Object Length -Sum).Sum) / 1MB)
        $livre = [Math]::Round((New-Object IO.DriveInfo 'C').AvailableFreeSpace / 1MB)
        Write-Output "Copia do cache: $mb MB (livres no C: $livre MB)"
        if ($livre -lt ($mb + 10240)) { throw 'Pouco espaco no C: para copiar o cache com folga de 10 GB.' }
        if (-not $DryRun) {
            $ErrorActionPreference = 'Continue'
            robocopy $cache $cacheBk /E /R:1 /W:1 /NP /NFL /NDL | Out-Null
            $rc = $LASTEXITCODE; $ErrorActionPreference = 'Stop'
            if ($rc -ge 8) { throw "robocopy falhou (codigo $rc)" }
        }
    }

    # 3) aplica ou reverte
    if ($Teste -eq 'Reverter') {
        if (Test-Path $env_txt) {
            Write-Output "Mandando $env_txt para a Lixeira"
            if (-not $DryRun) {
                Add-Type -AssemblyName Microsoft.VisualBasic
                [Microsoft.VisualBasic.FileIO.FileSystem]::DeleteFile($env_txt, 'OnlyErrorDialogs', 'SendToRecycleBin')
            }
        } else { Write-Output 'Nada a reverter: nao existe longshot_env.txt.' }
    } else {
        $texto = @("# Experimento $Teste, criado por C:\OtimizacaoPC\scripts\longshot_teste.ps1 em $stamp",
                   '# Para desfazer: longshot_teste.ps1 -Teste Reverter') + $linhas
        Write-Output "Conteudo de ${env_txt}:"; $texto | ForEach-Object { "  $_" }
        if (-not $DryRun) { [IO.File]::WriteAllLines($env_txt, $texto, (New-Object Text.UTF8Encoding $false)) }
    }
    if ($DryRun) { Write-Output 'DryRun: nada foi alterado.' }
    Write-Output 'FIM OK'
} catch {
    Write-Output "FIM ERRO: $($_.Exception.Message)"
} finally {
    Stop-Transcript | Out-Null
}
