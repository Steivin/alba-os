# Alba

Un escritorio Linux tranquilo, basado en Debian 13 y KDE Plasma. Esta es la versión 0.1, de prueba.

## Generar la ISO en GitHub (sin tener Linux)

1. Crea un repositorio **público** en GitHub, por ejemplo `alba-os`. En uno privado, el espacio gratuito para artefactos puede no alcanzar para la ISO.
2. Sube todo el contenido de esta carpeta, incluida la carpeta oculta `.github`, a la rama `main`.
3. Abre la pestaña **Actions**. La construcción empieza sola; también puedes lanzarla con **Construir ISO de Alba → Run workflow**.
4. Al terminar, entra a la ejecución y descarga de **Artifacts**:
   - `alba-iso`: la imagen y su suma de comprobación. Se borra a los 7 días.
   - `capturas-y-registro`: fotos del arranque en una máquina virtual y el registro completo.

Si falla, descarga `capturas-y-registro` y revisa el final de `construccion.log`.

## Generarla en un PC con Debian 13

    sudo ./construir.sh

La ISO queda en `salida/`. Hacen falta unos 25 GB libres.

## Probarla

1. Descomprime `alba-iso.zip`.
2. Grábala en una memoria USB de 8 GB o más con [balenaEtcher](https://etcher.balena.io) o Rufus (modo **DD**). **Borra todo lo que tenga la memoria.**
3. Arranca el PC desde la USB y elige la opción **Live**.

Entra sola al escritorio. Si pide clave: usuario `alba`, clave `live`.

> **No la instales todavía en un disco con datos.** El instalador puede borrar el disco completo y esta versión no se ha probado instalada. Primero úsala desde la USB. Al instalar, conecta el equipo a internet.

## Medir tu equipo

En la terminal:

    alba-info             # resumen del equipo, la memoria y el arranque
    alba-nivel ver        # nivel de efectos actual
    alba-nivel ligero     # sin desenfoque y animaciones cortas
    alba-nivel equilibrado
    alba-nivel completo

### Lenovo C355: probar el driver AMDGPU

En el menú de arranque, sobre la opción Live, pulsa `e` (o `Tab` en el menú antiguo) y agrega al final de la línea que empieza por `linux` o `vmlinuz`:

    radeon.cik_support=0 amdgpu.cik_support=1

Solo vale para ese arranque. Si la pantalla queda negra, reinicia sin agregarlo.

## Dónde está cada cosa

| Qué | Dónde |
|---|---|
| Paquetes incluidos | `config/package-lists/sistema.txt` |
| Colores | `herramientas/generar_colores.py` |
| Iconos, fondos y marcos de ventana | `herramientas/generar_arte.py` |
| Dock, menú, lupa y controles propios | `config/includes.chroot/usr/share/plasma/plasmoids/org.alba.*` |
| Orden de la barra y apps del dock | `config/includes.chroot/usr/share/plasma/look-and-feel/*/contents/layouts/` |
| Inicio de sesión | `config/includes.chroot/usr/share/sddm/themes/alba/` |
| Ajustes finales del sistema | `config/hooks/normal/0900-alba.hook.chroot` |

## Licencias

Los paquetes conservan sus licencias. Instrument Sans usa la SIL Open Font License, incluida junto a la tipografía. Alba no está afiliada a Debian, KDE ni Apple.
