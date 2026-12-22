# Espejo del iPhone (AirPlay en el PC)

Recibe en el **PC con Windows** la **Duplicación de pantalla (AirPlay)** del iPhone, en una ventana con forma de iPhone, y la enciendes/apagas desde un lanzador. Incluye un botón de **Ajustes** para activar o desactivar la regla del cortafuegos sin pelearte con la configuración de Windows.

![El Espejo del iPhone en marcha sobre Windows](docs/img/espejo-iphone.jpg)

> El iPhone duplicado en una ventana con forma de iPhone, encima del escritorio de Windows.

Por debajo usa [**UxPlay**](https://github.com/FDH2/UxPlay) (receptor AirPlay de código abierto); este repositorio es la **envoltura** que lo arranca, lo para, lo gestiona y lo integra en un panel de apps.

---

## ¿Qué hace?

- El iPhone ve un destino de AirPlay llamado **"PC de Victor"**; al duplicar la pantalla, se ve en el PC.
- Se **enciende y apaga** desde el lanzador (lo trata como un "servicio": mira si el proceso `uxplay.exe` está vivo).
- Botón **⚙ Ajustes**: un interruptor que **crea/activa o desactiva** la regla del cortafuegos de Windows para `uxplay.exe` (pide permiso de administrador solo al cambiarla).
- La ventana tiene **forma de iPhone** y se adapta al girar el móvil a horizontal.

## Requisitos

- **Windows** con PowerShell.
- **UxPlay** compilado (con MSYS2/UCRT64) y sus librerías de GStreamer. Por convención de este proyecto, las herramientas pesadas viven fuera de `C:` (p. ej. `D:\Herramientas\msys64` y `D:\Herramientas\UxPlay`).
- iPhone en la **misma red WiFi**.

## Puesta en marcha

1. **Compila UxPlay** siguiendo su documentación (cmake + ninja en UCRT64). Comprobación: `uxplay.exe -h` muestra la ayuda.
2. Ajusta en `arrancar.ps1` las rutas de `PATH` y `GST_PLUGIN_PATH` a tu instalación de MSYS2/UCRT64.
3. **Enciende:** `arrancar.ps1` — si no hay un UxPlay vivo, lanza `uxplay.exe -n "PC de Victor" -nh -p -vs d3d11videosink -fps 60` y manda la salida a `uxplay.log`.
4. En el **iPhone**: Centro de Control → *Duplicar pantalla* → **PC de Victor**.
5. **Apaga:** `parar.ps1` (`Stop-Process -Name uxplay`).

> Si el iPhone no ve "PC de Victor", casi siempre es el **cortafuegos** o el mDNS: activa la regla con ⚙ y revisa `uxplay.log`.

## Los scripts

| Script | Qué hace |
|--------|----------|
| `arrancar.ps1` | Arranca UxPlay (si no estaba ya) con las opciones de vídeo. |
| `parar.ps1` | Para el proceso `uxplay.exe`. |
| `ventana.ps1` | Da a la ventana la forma/el tamaño de un iPhone y la adapta al girar. |
| `firewall_estado.ps1` | Dice si la regla del cortafuegos existe y está activa (no necesita admin). |
| `firewall_activar.ps1` / `firewall_desactivar.ps1` | Crean/activan o desactivan la regla (necesitan admin). |

## Puertos y cortafuegos

- Puertos fijos de AirPlay: **TCP** 7000, 7001, 7100 · **UDP** 6000, 6001, 7011.
- La regla del cortafuegos es **de entrada, por programa** (`uxplay.exe`), solo en el perfil **Privado**, llamada `PantallaIphone - UxPlay`.

---

Envoltura hecha por [vsaainz](https://github.com/vsaainz) sobre [UxPlay](https://github.com/FDH2/UxPlay). Proyecto personal.
