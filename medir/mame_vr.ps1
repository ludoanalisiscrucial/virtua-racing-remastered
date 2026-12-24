param([string]$Script, [string]$Salida, [int]$Espera = 300, [string]$Extra = "",
  [Parameter(Mandatory)][string]$Rom, [Parameter(Mandatory)][string]$Mame)
# VR en MAME con un Lua (y el depurador sin ventana si -Extra "-debug -debugger none"); quita el aviso de la ROM interna.
# -Rom: tu ROM (original o parcheada). -Mame: la carpeta de MAME.
$m = $Mame   # carpeta de MAME
New-Item -ItemType Directory -Force $Salida | Out-Null
$Salida = (Resolve-Path $Salida).Path
$env:SVP_OUT = $Salida
$a = @('genesis', '-cart', "`"$Rom`"", '-window', '-nothrottle', '-skip_gameinfo', '-nomouse', '-sound', 'none',
  '-snapshot_directory', "`"$Salida`"", '-autoboot_script', "`"$Script`"", '-autoboot_delay', '0',
  '-keyboardprovider', 'win32') + ($Extra -split ' ' | Where-Object { $_ })
$p = Start-Process -FilePath "$m\mame.exe" -WorkingDirectory $m -PassThru -ArgumentList $a
Add-Type -Namespace W -Name U -MemberDefinition @'
[DllImport("user32.dll")] public static extern bool PostMessage(System.IntPtr h, uint m, System.IntPtr w, System.IntPtr l);
'@
for ($i = 0; $i -lt 12; $i++) {
  Start-Sleep -Milliseconds 1500
  if (Test-Path "$Salida\dispositivos.txt") { "aviso superado"; break }
  $p.Refresh(); $h = $p.MainWindowHandle
  if ($h -ne [IntPtr]::Zero) {
    [W.U]::PostMessage($h, 0x100, [IntPtr]0x20, [IntPtr]0x00390001) | Out-Null
    Start-Sleep -Milliseconds 120
    [W.U]::PostMessage($h, 0x101, [IntPtr]0x20, [IntPtr]0xC0390001) | Out-Null
  }
}
if (-not $p.WaitForExit($Espera * 1000)) { "sigue abierto tras $Espera s: lo cierro"; taskkill /PID $p.Id /T /F | Out-Null }
"salida MAME: $($p.ExitCode)"
