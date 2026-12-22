# Pantalla iPhone — diseño corto (14/12/2026)

## Para qué
Ver la pantalla del iPhone de Victor en el PC, sin cables, en una ventana con forma de iPhone. Se enciende y se apaga desde MisApps.

## Qué hace (aprobado por Victor)
- Tarjeta "Pantalla iPhone" en MisApps (tipo `servicio`), con Encender y Apagar.
- Al encenderla, el PC aparece en el iPhone como **"PC de Victor"** en Centro de control → Duplicar pantalla.
- La imagen se abre en una ventana vertical con proporción de iPhone (390×844 escalado al monitor), que gira si el móvil se pone en horizontal.
- Solo dentro del wifi de casa (red privada).
- En la descripción de la tarjeta van los pasos para conectar.

## No hace
- No controla el iPhone desde el PC (Apple no lo permite por AirPlay).
- No graba (se puede añadir más adelante).

## Restricciones
- iOS no deja compartir la pantalla desde el navegador, así que no vale una página web: hace falta un receptor AirPlay.
- Escribir un receptor AirPlay propio no es viable por el cifrado de Apple.

## Enfoques
1. **UxPlay** (código abierto, receptor AirPlay) compilado con MSYS2 y envuelto en scripts de arrancar y parar para MisApps. **Elegido**: es gratis, está mantenido y no tiene anuncios.
2. Un receptor comercial (LonelyScreen, 5KPlayer…): no hace falta compilar, pero tiene licencias o anuncios y es menos controlable desde scripts.
3. Una página web en el iPhone que comparte su pantalla: imposible, Safari en iOS no tiene getDisplayMedia.

## Cómo (decisiones de Claude)
- Código en `PROYECTOS REALIZADOS\PantallaIphone`: `arrancar.ps1`, `parar.ps1`, `uxplay.log`.
- UxPlay se compila desde la rama principal, cuyo mDNS integrado evita el Bonjour SDK, que pide cuenta de desarrollador de Apple. Si eso falla, se instala el servicio Bonjour.
- Opciones: `-n "PC de Victor" -nh -p` (puertos fijos 7000-7001/7100 TCP, 6000-6001/7011 UDP), `-vs d3d11videosink`, `-fps 60`.
- Regla de firewall para `uxplay.exe`, solo en el perfil Privado.
