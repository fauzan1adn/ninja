Add-Type -AssemblyName System.Drawing
Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
public class NSCapture {
    [DllImport("user32.dll")] public static extern bool PrintWindow(IntPtr h, IntPtr d, uint f);
}
'@
$process = Get-Process ninja_saga | Where-Object { $_.MainWindowHandle -ne 0 } | Select-Object -First 1
if (-not $process) { throw 'Ninja Saga window not found' }
$bmp = New-Object System.Drawing.Bitmap 960,550
$g = [System.Drawing.Graphics]::FromImage($bmp)
$dc = $g.GetHdc()
try { if (-not [NSCapture]::PrintWindow($process.MainWindowHandle,$dc,2)) { throw 'PrintWindow failed' } }
finally { $g.ReleaseHdc($dc) }
try { $bmp.Save((Join-Path $PSScriptRoot 'desktop-screen.png')) }
finally { $g.Dispose(); $bmp.Dispose() }
