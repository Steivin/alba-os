#!/bin/bash
# Construye la ISO de Alba. Se ejecuta como root en Debian 13 (o en su contenedor).
set -euo pipefail
raiz="$(cd "$(dirname "$0")" && pwd)"
salida="${SALIDA:-$raiz/salida}"
obra="${OBRA:-/var/tmp/alba-obra}"
espejo="${ESPEJO:-http://deb.debian.org/debian/}"
areas="main contrib non-free non-free-firmware"
aviso() { if [ -n "${GITHUB_ACTIONS:-}" ]; then echo "::warning::$*"; else echo "AVISO: $*" >&2; fi; }
grupo() { if [ -n "${GITHUB_ACTIONS:-}" ]; then echo "::group::$*"; else echo "== $*"; fi; }
fin() { if [ -n "${GITHUB_ACTIONS:-}" ]; then echo "::endgroup::"; fi; }

[ "$(id -u)" = 0 ] || { echo "Ejecutalo como root." >&2; exit 1; }
. /etc/os-release
[ "${VERSION_CODENAME:-}" = trixie ] || { echo "Se necesita Debian 13 (trixie)." >&2; exit 1; }

grupo "Herramientas"
export DEBIAN_FRONTEND=noninteractive
echo "deb $espejo trixie $areas" > /etc/apt/sources.list.d/alba-construccion.list
apt-get update
apt-get install -y --no-install-recommends live-build librsvg2-bin python3 ca-certificates xz-utils
fin

grupo "Preparar archivos"
rm -rf "$obra"; mkdir -p "$obra" "$salida"
cp -a "$raiz/config" "$raiz/herramientas" "$obra/"
cd "$obra"
python3 herramientas/generar_arte.py
python3 herramientas/generar_colores.py
chown -R root:root config
find config -type d -exec chmod 755 {} +
find config -type f -exec chmod 644 {} +
chmod 755 config/hooks/normal/*.hook.chroot config/includes.chroot/usr/bin/* config/includes.chroot/usr/lib/live/config/*
fin

grupo "Comprobar paquetes"
lista=config/package-lists/alba.list.chroot; : > "$lista"; faltan=""
while IFS= read -r p; do
    p="${p%%#*}"; p="${p//[[:space:]]/}"
    [ -n "$p" ] || continue
    oblig=0; if [ "${p:0:1}" = '!' ]; then oblig=1; p="${p:1}"; fi
    cand="$(LC_ALL=C apt-cache policy "$p" | awk '/Candidate:/{print $2}')"
    if [ -n "$cand" ] && [ "$cand" != "(none)" ]; then echo "$p" >> "$lista"
    elif [ "$oblig" = 1 ]; then faltan="$faltan $p"
    else aviso "Paquete opcional no encontrado, se omite: $p"; fi
done < config/package-lists/sistema.txt
rm config/package-lists/sistema.txt
[ -z "$faltan" ] || { echo "ERROR: faltan paquetes imprescindibles:$faltan" >&2; exit 1; }
echo "$(wc -l < "$lista") paquetes seleccionados"
fin

grupo "Configurar"
extra=()
# zstd se descomprime mucho mas rapido que xz en procesadores modestos
if grep -q 'chroot-squashfs-compression-type' /usr/lib/live/build/config; then extra+=(--chroot-squashfs-compression-type zstd); fi
lb config noauto \
    --mode debian --distribution trixie --architecture amd64 --linux-flavours amd64 \
    --archive-areas "$areas" \
    --mirror-bootstrap "$espejo" --mirror-binary "$espejo" \
    --security true --updates true \
    --debian-installer none --apt-recommends true \
    --firmware-chroot false --firmware-binary false --memtest none \
    --binary-image iso-hybrid --image-name alba-0.1 \
    --iso-application "Alba" --iso-volume "ALBA_0_1" --iso-publisher "Alba" \
    --bootappend-live "boot=live components quiet splash hostname=alba username=alba user-fullname=Alba locales=es_CO.UTF-8 keyboard-layouts=latam timezone=America/Bogota" \
    "${extra[@]}"
fin

grupo "Construir (tarda bastante)"
lb build 2>&1 | tee "$salida/construccion.log"
fin

iso="$(find . -maxdepth 1 -name '*.iso' | head -1)"
[ -n "$iso" ] || { echo "ERROR: no se genero la ISO. Revisa construccion.log" >&2; exit 1; }
mv "$iso" "$salida/alba-0.1-amd64.iso"
(cd "$salida" && sha256sum alba-0.1-amd64.iso > alba-0.1-amd64.iso.sha256 && ls -lh)
