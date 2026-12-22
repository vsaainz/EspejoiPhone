# Pantalla iPhone: plan de implementación

**Objetivo:** recibir en el PC la Duplicación de pantalla (AirPlay) del iPhone, en una ventana con forma de iPhone, encendida y apagada desde MisApps, más un botón ⚙ de Ajustes para activar o desactivar la regla del firewall.

**Arquitectura:** UxPlay compilado con MSYS2 en `D:\Herramientas`, con lo mínimo posible en C:. Los scripts PowerShell de la carpeta de la app lo arrancan y lo paran. MisApps lo trata como `servicio` y gana un campo genérico `Ajustes` (interruptores con scripts de estado, activar y desactivar).

**Diseño:** `DISENO.md` (en esta misma carpeta).

## Restricciones globales
- Herramientas pesadas fuera de C: MSYS2 en `D:\Herramientas\msys64`, código y compilación de UxPlay en `D:\Herramientas\UxPlay`.
- Nombre en el iPhone: `PC de Victor` (`-n "PC de Victor" -nh`).
- Puertos fijos `-p` (TCP 7000, 7001, 7100; UDP 6000, 6001, 7011).
- Firewall: una regla de entrada por programa para `uxplay.exe`, solo en el perfil Privado, llamada `PantallaIphone - UxPlay`.
- Código C#: prefijos strX/iX/bX, FuncionX, todo en español (convenciones de Victor).

## Puntos a vigilar
1. El iPhone no ve "PC de Victor": falta mDNS o el firewall bloquea, y el log lo tiene que decir claro.
2. Se pulsa Encender dos veces: no se arrancan dos UxPlay.
3. Se cancela la ventana de administrador (UAC) al cambiar un ajuste: el interruptor vuelve a su estado real y sale un aviso.
4. El móvil gira a horizontal: la ventana se adapta.
5. Si se cierra MisApps, UxPlay sigue vivo, y se puede parar después igual.

---

### Tarea 1: compilar UxPlay
- `git clone https://github.com/FDH2/UxPlay D:\Herramientas\UxPlay`, compilar en `build` (cmake + ninja, UCRT64).
- Primero sin Bonjour (mDNS integrado de la rama principal). Si cmake pide dns_sd, decirlo a Victor antes de instalar Bonjour.
- Comprobación: `uxplay.exe -h` muestra la ayuda.

### Tarea 2: scripts de la app (`PROYECTOS REALIZADOS\PantallaIphone`)
- `arrancar.ps1`: si ya hay un `uxplay.exe` vivo, no hace nada. Si no, pone `PATH` y `GST_PLUGIN_PATH` de `D:\Herramientas\msys64\ucrt64` y lanza `uxplay.exe -n "PC de Victor" -nh -p -vs d3d11videosink -fps 60` con la salida a `uxplay.log`.
- `parar.ps1`: `Stop-Process -Name uxplay`.
- `firewall_estado.ps1`: escribe `si` si la regla existe y está activa, si no `no` (no necesita administrador).
- `firewall_activar.ps1`: crea la regla si no existe y la activa. `firewall_desactivar.ps1`: la desactiva. Los dos necesitan administrador.
- Comprobación: arrancar.ps1 → el proceso está vivo y el log dice que espera conexión. parar.ps1 → el proceso desaparece.

### Tarea 3: Ajustes en MisApps
- `GestorApps.cs`: clase `Ajuste { Id, Nombre, Descripcion, ScriptEstado, ScriptActivar, ScriptDesactivar, bool Admin }`, y `App.Ajustes : List<Ajuste>`.
  - `Task<List<object>> FuncionAjustesAsync(string strId)` → `{ ajuste, bActivo }`, donde bActivo es la salida del script de estado igual a `si`.
  - `Task<string> FuncionCambiarAjusteAsync(string strId, string strAjuste, bool bActivar)`: si `Admin`, lanza PowerShell con `Verb = "runas"` y espera a que termine. Si se cancela el UAC, devuelve "Cancelado: no se cambió nada.".
- `Program.cs`: `GET /api/apps/{strId}/ajustes`, `POST /api/apps/{strId}/ajustes/{strAjuste}/{activar|desactivar}` (con cabecera X-MisApps).
- `index.html`: botón mini ⚙ en las tarjetas que tienen Ajustes. Abre un diálogo con un interruptor por ajuste, su descripción y su estado real, que se relee después de cada cambio.
- `apps.json`: entrada `pantalla-iphone` (tipo servicio, ProcesoContiene `uxplay.exe`, Log `uxplay.log`, Ajustes con `firewall`).
- Comprobación: `dotnet build` sin errores. En la página aparece la tarjeta, el ⚙ abre el diálogo y el estado del firewall coincide con `Get-NetFirewallRule`.

### Tarea 4: prueba real con el iPhone
- Activar la regla del firewall desde ⚙ (Victor acepta el UAC), Encender, y en el iPhone Duplicar pantalla → PC de Victor.
- Comprobar que se ve en vertical y que se adapta al girar. Ajustar las opciones de vídeo si hace falta.
- Actualizar la memoria (`proyecto-misapps`) y añadir una nota en `CLAUDE.md` del repositorio.
