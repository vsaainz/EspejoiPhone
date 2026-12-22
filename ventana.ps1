# Coloca la ventana de UxPlay: alto = 75% del monitor, misma proporción que el iPhone, centrada,
# y le pone el título "Espejo del iPhone de Victor". Se reajusta al girar el móvil.
# Lo lanza arrancar.ps1 y termina solo cuando UxPlay se cierra. Si mueves o cambias de tamaño la ventana
# a mano, se respeta hasta que el iPhone cambie de tamaño (girar) o se vuelva a conectar.
$dPorcentajeAlto  = 0.75
$dMaximoAncho     = 0.90
$strTitulo        = 'Espejo del iPhone de Victor'
$strLog           = Join-Path $PSScriptRoot 'uxplay.log'

Add-Type -TypeDefinition @"
using System;
using System.Collections.Generic;
using System.Runtime.InteropServices;
using System.Text;
public static class VentanaEspejo {
    [StructLayout(LayoutKind.Sequential)] public struct RECT { public int Left, Top, Right, Bottom; }
    [StructLayout(LayoutKind.Sequential)] public struct MONITORINFO { public int cbSize; public RECT rcMonitor; public RECT rcWork; public int dwFlags; }
    delegate bool EnumProc(IntPtr h, IntPtr l);
    [DllImport("user32.dll")] static extern bool EnumWindows(EnumProc f, IntPtr l);
    [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
    [DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr h);
    [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out RECT r);
    [DllImport("user32.dll")] public static extern bool GetClientRect(IntPtr h, out RECT r);
    [DllImport("user32.dll")] public static extern bool SetWindowPos(IntPtr h, IntPtr after, int x, int y, int cx, int cy, uint flags);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] public static extern bool SetWindowText(IntPtr h, string t);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern int GetWindowText(IntPtr h, StringBuilder sb, int n);
    [DllImport("user32.dll")] static extern IntPtr MonitorFromWindow(IntPtr h, uint flags);
    [DllImport("user32.dll")] static extern bool GetMonitorInfo(IntPtr m, ref MONITORINFO mi);
    [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();

    /// Ventanas visibles (con tamaño) del proceso.
    public static List<IntPtr> FuncionVentanas(uint iPid) {
        var lst = new List<IntPtr>();
        EnumWindows((h, l) => {
            uint p; GetWindowThreadProcessId(h, out p);
            RECT r;
            if (p == iPid && IsWindowVisible(h) && GetWindowRect(h, out r) && r.Right - r.Left > 50) lst.Add(h);
            return true;
        }, IntPtr.Zero);
        return lst;
    }
    public static string FuncionTitulo(IntPtr h) { var sb = new StringBuilder(256); GetWindowText(h, sb, 256); return sb.ToString(); }
    public static MONITORINFO FuncionMonitor(IntPtr h) {
        var mi = new MONITORINFO(); mi.cbSize = Marshal.SizeOf(typeof(MONITORINFO));
        GetMonitorInfo(MonitorFromWindow(h, 2), ref mi); return mi;
    }
}
"@
[VentanaEspejo]::SetProcessDPIAware() | Out-Null

# Último tamaño de vídeo que dice el log (al conectar y al girar el móvil)
function FuncionTamanoVideo {
    try {
        $lstLineas = @(Get-Content $strLog -Tail 400 -ErrorAction Stop)
        for ($i = $lstLineas.Count - 1; $i -ge 0; $i--) {
            if ($lstLineas[$i] -match 'PANTALLAIPHONE_TAMANO (\d+)x(\d+)') { return "$($matches[1])x$($matches[2])" }
            if ($lstLineas[$i] -match 'geometry is \(w,h\)=\((\d+),(\d+)\)') { return "$($matches[1])x$($matches[2])" }
        }
    } catch { }
    return ''
}

# Ajusta tamaño y posición de la ventana para un vídeo de iAncho x iAlto
function FuncionColocar([IntPtr]$hVentana, [int]$iAncho, [int]$iAlto) {
    $mi = [VentanaEspejo]::FuncionMonitor($hVentana)
    $iMonAlto  = $mi.rcMonitor.Bottom - $mi.rcMonitor.Top
    $iMonAncho = $mi.rcMonitor.Right - $mi.rcMonitor.Left
    $dAltoCliente  = $iMonAlto * $dPorcentajeAlto
    $dAnchoCliente = $dAltoCliente * $iAncho / $iAlto
    if ($dAnchoCliente -gt $iMonAncho * $dMaximoAncho) {
        $dAnchoCliente = $iMonAncho * $dMaximoAncho
        $dAltoCliente  = $dAnchoCliente * $iAlto / $iAncho
    }
    # Sumar el borde y la barra de título (diferencia entre ventana y zona de dibujo)
    $rVentana = New-Object VentanaEspejo+RECT; $rCliente = New-Object VentanaEspejo+RECT
    [VentanaEspejo]::GetWindowRect($hVentana, [ref]$rVentana) | Out-Null
    [VentanaEspejo]::GetClientRect($hVentana, [ref]$rCliente) | Out-Null
    $iBordeX = ($rVentana.Right - $rVentana.Left) - ($rCliente.Right - $rCliente.Left)
    $iBordeY = ($rVentana.Bottom - $rVentana.Top) - ($rCliente.Bottom - $rCliente.Top)
    $iAnchoTotal = [int]$dAnchoCliente + $iBordeX
    $iAltoTotal  = [int]$dAltoCliente + $iBordeY
    $rTrabajo = $mi.rcWork
    $iX = $rTrabajo.Left + [int](($rTrabajo.Right - $rTrabajo.Left - $iAnchoTotal) / 2)
    $iY = $rTrabajo.Top + [int](($rTrabajo.Bottom - $rTrabajo.Top - $iAltoTotal) / 2)
    if ($iY -lt $rTrabajo.Top) { $iY = $rTrabajo.Top }
    # 0x0014 = SWP_NOZORDER | SWP_NOACTIVATE
    [VentanaEspejo]::SetWindowPos($hVentana, [IntPtr]::Zero, $iX, $iY, $iAnchoTotal, $iAltoTotal, 0x0014) | Out-Null
}

$hUltima = [IntPtr]::Zero; $strUltimoTamano = ''; $dtAplicarHasta = [DateTime]::MinValue
while ($true) {
    $proceso = Get-Process -Name uxplay -ErrorAction SilentlyContinue | Select-Object -First 1
    if (-not $proceso) { break }
    $hVentana = [VentanaEspejo]::FuncionVentanas([uint32]$proceso.Id) | Select-Object -First 1
    if ($hVentana) {
        if ([VentanaEspejo]::FuncionTitulo($hVentana) -ne $strTitulo) { [VentanaEspejo]::SetWindowText($hVentana, $strTitulo) | Out-Null }
        $strTamano = FuncionTamanoVideo
        # Ventana nueva o vídeo de otro tamaño: colocar, y repetirlo 2 s por si el reproductor la redimensiona después
        if ($strTamano -ne '' -and ($hVentana -ne $hUltima -or $strTamano -ne $strUltimoTamano)) {
            $hUltima = $hVentana; $strUltimoTamano = $strTamano; $dtAplicarHasta = (Get-Date).AddSeconds(2)
        }
        if ((Get-Date) -lt $dtAplicarHasta) {
            $partes = $strTamano.Split('x')
            FuncionColocar $hVentana ([int]$partes[0]) ([int]$partes[1])
        }
    } else { $hUltima = [IntPtr]::Zero }
    Start-Sleep -Milliseconds 300
}