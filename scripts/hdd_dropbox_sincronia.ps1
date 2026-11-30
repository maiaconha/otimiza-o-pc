# hdd_dropbox_sincronia.ps1 - SO LEITURA. Para cada arquivo de D:\Dropbox, le a marca do Windows (Cloud Files API)
# que diz se o arquivo esta sincronizado com a nuvem (IN_SYNC) ou nao. Abre cada arquivo so com permissao de ler
# atributos (FILE_READ_ATTRIBUTES + OPEN_REPARSE_POINT): nao le o conteudo, nao baixa nada, nao muda nada.
# -Completo: confere todos os arquivos das pastas listadas em -Pastas. Nas outras, confere ate -Amostra arquivos.
param(
    [string]$Raiz = 'D:\Dropbox',
    [string[]]$Pastas = @(),
    [int]$Amostra = 400,
    [string]$Saida = 'C:\OtimizacaoPC\medicoes\hdd'
)
$ErrorActionPreference = 'Continue'
$ts = Get-Date -Format 'yyyyMMdd_HHmmss'
New-Item -ItemType Directory -Force $Saida | Out-Null
Start-Transcript -Path "C:\OtimizacaoPC\logs\hdd_dropbox_sincronia_$ts.log" | Out-Null
try {
Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
using Microsoft.Win32.SafeHandles;
public static class CfLer {
    [DllImport("kernel32.dll", SetLastError=true, CharSet=CharSet.Unicode)]
    static extern SafeFileHandle CreateFileW(string n, uint acc, uint share, IntPtr sa, uint disp, uint flags, IntPtr t);
    [DllImport("cldapi.dll")]
    static extern int CfGetPlaceholderInfo(SafeFileHandle h, int infoClass, IntPtr buf, uint len, out uint ret);
    // retorna: 1 = sincronizado, 0 = NAO sincronizado, -1 = nao e arquivo do Dropbox (nunca enviado), -2 = erro ao abrir
    public static int Estado(string caminho) {
        using (SafeFileHandle h = CreateFileW("\\\\?\\" + caminho, 0x80, 7, IntPtr.Zero, 3, 0x02200000, IntPtr.Zero)) {
            if (h.IsInvalid) return -2;
            IntPtr b = Marshal.AllocHGlobal(1024);
            try {
                uint r; int hr = CfGetPlaceholderInfo(h, 0, b, 1024, out r);
                if (hr != 0 && hr != unchecked((int)0x800700EA)) return -1;
                return Marshal.ReadInt32(b, 4);   // CF_PLACEHOLDER_BASIC_INFO.InSyncState
            } finally { Marshal.FreeHGlobal(b); }
        }
    }
}
'@
    $RECALL = 0x400000 -bor 0x40000 -bor 0x1000
    $todas = @(Get-ChildItem -LiteralPath $Raiz -Force -Directory -ErrorAction SilentlyContinue | Where-Object Name -ne '.dropbox.cache')
    $res = New-Object System.Collections.Generic.List[object]
    $naoSinc = New-Object System.Collections.Generic.List[object]
    foreach ($p in $todas) {
        $completo = ($Pastas.Count -eq 0) -or ($Pastas -contains $p.Name)
        $limite = if ($completo) { [int]::MaxValue } else { $Amostra }
        $c = @{ sinc=0; nao=0; fora=0; erro=0; nuvem=0; bytesNao=[double]0; total=0 }
        $pilha = New-Object System.Collections.Generic.Stack[string]; $pilha.Push($p.FullName)
        while ($pilha.Count -gt 0 -and $c.total -lt $limite) {
            $d = $pilha.Pop()
            try { $itens = @(([IO.DirectoryInfo]$d).EnumerateFileSystemInfos('*')) } catch { $c.erro++; continue }
            foreach ($i in $itens) {
                if ($c.total -ge $limite) { break }
                $a = [int]$i.Attributes
                if ($a -band 0x10) { $pilha.Push($i.FullName); continue }
                $c.total++
                if ($a -band $RECALL) { $c.nuvem++; $c.sinc++; continue }   # so on-line: o conteudo so existe na nuvem
                $e = [CfLer]::Estado($i.FullName)
                switch ($e) {
                    1 { $c.sinc++ }
                    0 { $c.nao++; $c.bytesNao += $i.Length; if ($naoSinc.Count -lt 20000) { $naoSinc.Add([pscustomobject]@{Arquivo=$i.FullName; Bytes=$i.Length; Estado='NAO sincronizado'}) } }
                    -1 { $c.fora++; $c.bytesNao += $i.Length; if ($naoSinc.Count -lt 20000) { $naoSinc.Add([pscustomobject]@{Arquivo=$i.FullName; Bytes=$i.Length; Estado='nunca enviado'}) } }
                    default { $c.erro++ }
                }
            }
        }
        $o = [pscustomobject]@{ Pasta=$p.Name; Modo=$(if($completo){'completo'}else{"amostra $Amostra"}); Conferidos=$c.total
            Sincronizados=$c.sinc; SoNaNuvem=$c.nuvem; NaoSinc=$c.nao; NuncaEnviados=$c.fora; Erros=$c.erro
            GB_pendente=[math]::Round($c.bytesNao/1GB,3); PctOK=$(if($c.total){[math]::Round(100*$c.sinc/$c.total,1)}else{$null}) }
        $res.Add($o)
        Write-Host ("{0,-48} {1,-12} {2,7} ok {3,6:N1}%  nao {4,5}  nunca {5,5}  erro {6,4}  pend {7,7:N3} GB" -f $o.Pasta,$o.Modo,$o.Conferidos,$o.PctOK,$o.NaoSinc,$o.NuncaEnviados,$o.Erros,$o.GB_pendente)
    }
    $res | Export-Csv (Join-Path $Saida "dropbox_sincronia_$ts.csv") -NoTypeInformation -Encoding UTF8
    $naoSinc | Export-Csv (Join-Path $Saida "dropbox_nao_sincronizados_$ts.csv") -NoTypeInformation -Encoding UTF8
    Write-Host ("Arquivos conferidos: {0}. Nao sincronizados/nunca enviados: {1}." -f ($res | Measure-Object Conferidos -Sum).Sum, $naoSinc.Count)
    Write-Host 'FIM OK'
} catch { Write-Host "Erro: $($_.Exception.Message)"; Write-Host 'FIM ERRO' }
finally { Stop-Transcript | Out-Null }
