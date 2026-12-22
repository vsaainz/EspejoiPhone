# Arranca el receptor AirPlay (UxPlay): el iPhone verá "PC de Victor" en Duplicar pantalla.
# La salida va a uxplay.log. Si ya está en marcha no hace nada.
$strCarpeta = $PSScriptRoot
$strUxPlay  = 'D:\Herramientas\UxPlay\build\uxplay.exe'
$strUcrt    = 'D:\Herramientas\msys64\ucrt64\bin'

if (Get-Process -Name uxplay -ErrorAction SilentlyContinue) { Write-Output 'UxPlay ya estaba en marcha.'; exit 0 }
if (-not (Test-Path $strUxPlay)) { Write-Output "No encuentro $strUxPlay (hay que compilarlo)."; exit 1 }

# UxPlay y GStreamer necesitan las DLL de MSYS2 en el PATH
$env:PATH = "$strUcrt;$env:PATH"

# -n/-nh: nombre que sale en el iPhone · -p: puertos fijos (firewall) · -vs: ventana Direct3D · -fps: fluidez
# -vd/-vc: decodificar y convertir en la GPU (Direct3D 11), sin pasar por el procesador
# -s 1920x1920@60: en vertical el iPhone llega a ~886x1920 (con 1920x1080 llegaba a 498x1080)
# -vsync no: pintar cada fotograma al llegar. Medido 14/12/2026: 58-60 fps sin apenas pérdidas.
# Para volver a medir, añadir -FPSdata (estadísticas en el log)
$strOpciones = '-n "PC de Victor" -nh -p -vd d3d11h264dec -vc d3d11convert -vs d3d11videosink -s 1920x1920@60 -fps 60 -vsync no'
# Se lanza uxplay.exe directamente (sin cmd delante), para que MisApps solo vea un proceso con "uxplay.exe"
$strLog = Join-Path $strCarpeta 'uxplay.log'
$strErrores = Join-Path $strCarpeta 'uxplay_errores.log'
# -NoNewWindow y NO -WindowStyle Hidden: Hidden también esconde la ventana de vídeo (14/12/2026)
Start-Process $strUxPlay -ArgumentList $strOpciones -WorkingDirectory $strCarpeta -NoNewWindow `
    -RedirectStandardOutput $strLog -RedirectStandardError $strErrores

# Vigilante que coloca la ventana (75% del alto del monitor, centrada) y le pone título; acaba solo con UxPlay
Get-CimInstance Win32_Process -Filter "Name='powershell.exe'" | Where-Object { $_.CommandLine -like '*PantallaIphone*ventana.ps1*' } |
    ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
Start-Process powershell.exe -ArgumentList "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$(Join-Path $strCarpeta 'ventana.ps1')`"" -WindowStyle Hidden

Write-Output 'UxPlay arrancado: en el iPhone, Centro de control > Duplicar pantalla > PC de Victor.'