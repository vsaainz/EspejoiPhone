# Desactiva la regla del firewall de UxPlay (no la borra). Necesita administrador.
Disable-NetFirewallRule -DisplayName 'PantallaIphone - UxPlay' -ErrorAction SilentlyContinue
exit 0