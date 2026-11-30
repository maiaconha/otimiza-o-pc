# Captura a tela a cada N segundos SO quando a janela da frente e o Fortnite (titulo "Fortnite"), para catalogar o Armario.
# Nao mexe no jogo (captura normal do Windows, como o Print Screen). Pula quadros iguais ao anterior.
# Para parar antes: criar o arquivo PARAR na pasta de saida, ou esperar -Minutos.
param([int]$Minutos = 20, [int]$Segundos = 3, [string]$Saida = "$env:TEMP\claude\7757939bffd3d001\7bc4ee56-6e0b-49e6-8ee4-bdecbcf25364\scratchpad\armario")
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
Add-Type @'
using System; using System.Runtime.InteropServices; using System.Text;
public static class FgWin {
  [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern int GetWindowText(IntPtr h, StringBuilder s, int n);
  public static string Title() { var sb = new StringBuilder(256); GetWindowText(GetForegroundWindow(), sb, 256); return sb.ToString(); }
}
'@
New-Item -ItemType Directory -Force $Saida | Out-Null
$fim = (Get-Date).AddMinutes($Minutos); $n = 0; $lastHash = ''
$screen = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds
while ((Get-Date) -lt $fim -and -not (Test-Path "$Saida\PARAR")) {
    if ([FgWin]::Title().Trim() -eq 'Fortnite') {
        $bmp = New-Object System.Drawing.Bitmap $screen.Width, $screen.Height
        $gfx = [System.Drawing.Graphics]::FromImage($bmp); $gfx.CopyFromScreen($screen.Location, [System.Drawing.Point]::Empty, $screen.Size)
        $ms = New-Object IO.MemoryStream; $bmp.Save($ms, [System.Drawing.Imaging.ImageFormat]::Png)
        $hash = [BitConverter]::ToString((New-Object Security.Cryptography.MD5CryptoServiceProvider).ComputeHash($ms.ToArray()))
        if ($hash -ne $lastHash) { $n++; [IO.File]::WriteAllBytes(("{0}\armario_{1:D3}.png" -f $Saida, $n), $ms.ToArray()); $lastHash = $hash }
        $gfx.Dispose(); $bmp.Dispose(); $ms.Dispose()
    }
    Start-Sleep $Segundos
}
"capturas: $n em $Saida"
'FIM OK'
