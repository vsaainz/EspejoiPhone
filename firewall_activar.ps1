# Crea (si no existe) y activa la regla de entrada para uxplay.exe, solo en redes privadas. Necesita administrador.
$strNombre = 'PantallaIphone - UxPlay'
$strUxPlay = 'D:\Herramientas\UxPlay\build\uxplay.exe'
if (Get-NetFirewallRule -DisplayName $strNombre -ErrorAction SilentlyContinue) {
    Enable-NetFirewallRule -DisplayName $strNombre
} else {
    New-NetFirewallRule -DisplayName $strNombre -Description 'Duplicar pantalla del iPhone (AirPlay) en el PC. Creada desde MisApps.' `
        -Direction Inbound -Program $strUxPlay -Action Allow -Profile Private -Protocol Any | Out-Null
}