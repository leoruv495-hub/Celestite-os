#!/bin/bash
# Celestite OS per Raspberry Pi: immagine .img da scrivere sulla scheda SD (basata su Raspberry Pi OS, tramite pi-gen).
# Da lanciare su Debian/Ubuntu con Docker e internet:
#   ./build-raspberry.sh armhf   -> 32 bit: funziona su TUTTI i Raspberry (Pi 1, Zero, 2, 3, 4, 400, 5, Zero 2)
#   ./build-raspberry.sh arm64   -> 64 bit: solo Pi 3, 4, 400, 5, Zero 2 (più veloce sui modelli recenti)
# NOTA: non provato dal creatore; può servire qualche ritocco (rami di pi-gen, nomi dei pacchetti).
# Su Pi 1 e Zero (processore lento, 512 MB) XFCE sarà lento: usa quei modelli solo per prove.
set -euo pipefail

ARCH="${1:-armhf}"
KIT="$(cd "$(dirname "$0")/.." && pwd)"
WORK="${WORK:-$KIT/build-raspberry}"

case "$ARCH" in
  armhf) BRANCH="master" ;;
  arm64) BRANCH="arm64" ;;
  *) echo "Uso: $0 [armhf|arm64]"; exit 1 ;;
esac

rm -rf "$WORK" && mkdir -p "$WORK" && cd "$WORK"
git clone --depth 1 --branch "$BRANCH" https://github.com/RPi-Distro/pi-gen.git
cd pi-gen

# Configurazione
cp "$KIT/raspberry/config" ./config

# Stage personalizzato: desktop XFCE + app da telefono + tema Celestite
cp -a "$KIT/raspberry/stage-celestite" ./stage-celestite
mkdir -p stage-celestite/00-apps stage-celestite/01-overlay/files
cp "$KIT/packages/apps.list" stage-celestite/00-apps/00-packages
cat >> stage-celestite/00-apps/00-packages <<'EOF'
xserver-xorg
xfce4
xfce4-terminal
lightdm
plymouth
plymouth-themes
chromium
EOF
cp -a "$KIT/overlay/." stage-celestite/01-overlay/files/
cp "$KIT/raspberry/01-run.sh" stage-celestite/01-overlay/01-run.sh
chmod +x stage-celestite/01-overlay/01-run.sh stage-celestite/prerun.sh
touch stage-celestite/EXPORT_IMAGE
touch stage2/SKIP_IMAGES   # non esportare anche l'immagine "lite"

./build-docker.sh
ls -la deploy/
echo "Immagine in: $WORK/pi-gen/deploy/  -> scrivila sulla scheda SD con Raspberry Pi Imager (\"Usa personalizzata\")"
