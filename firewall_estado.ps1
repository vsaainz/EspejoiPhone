# Escribe "si" si la regla del firewall de UxPlay existe y está activa; si no, "no". No necesita administrador.
$regla = Get-NetFirewallRule -DisplayName 'PantallaIphone - UxPlay' -ErrorAction SilentlyContinue
if ($regla -and @($regla | Where-Object { $_.Enabled -eq 'True' }).Count -gt 0) { 'si' } else { 'no' }