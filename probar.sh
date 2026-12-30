#!/bin/bash
# Arranca la ISO en una maquina virtual y toma capturas de pantalla.
# Uso: ./probar.sh salida/alba-0.1-amd64.iso carpeta_de_capturas
set -euo pipefail
iso="$1"; dir="${2:-capturas}"; mkdir -p "$dir"
mon="$(mktemp -u)"; acel=(-cpu max); espera=(120 300 600)
if [ -w /dev/kvm ]; then acel=(-enable-kvm -cpu host); espera=(25 90 150); fi
qemu-system-x86_64 "${acel[@]}" -m 4096 -smp 2 -vga virtio -display none -no-reboot \
    -cdrom "$iso" -boot d -monitor "unix:$mon,server,nowait" &
vm=$!
trap 'kill "$vm" 2>/dev/null || true' EXIT
antes=0
for s in "${espera[@]}"; do
    sleep $((s - antes)); antes=$s
    kill -0 "$vm" 2>/dev/null || { echo "ERROR: la maquina virtual se cerro" >&2; exit 1; }
    echo "screendump /tmp/alba.ppm" | socat - "UNIX-CONNECT:$mon" >/dev/null
    sleep 2
    convert /tmp/alba.ppm "$dir/a-los-${s}s.png"
    echo "Captura a los ${s}s"
done
