# Para el receptor AirPlay (UxPlay) y su vigilante de ventana, y espera a que desaparezcan.
Get-Process -Name uxplay -ErrorAction SilentlyContinue | Stop-Process -Force
Get-CimInstance Win32_Process -Filter "Name='powershell.exe'" | Where-Object { $_.CommandLine -like '*PantallaIphone*ventana.ps1*' } |
    ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
for ($i = 0; $i -lt 20 -and (Get-Process -Name uxplay -ErrorAction SilentlyContinue); $i++) { Start-Sleep -Milliseconds 250 }
Write-Output 'UxPlay parado.'
