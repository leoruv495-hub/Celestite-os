#!/bin/bash
# Applica sfondo e nome Celestite OS a un telefono con postmarketOS (collegato via USB o Wi-Fi).
# Uso: ./phone/celestite-apply.sh utente@172.16.42.1
set -euo pipefail
KIT="$(cd "$(dirname "$0")/.." && pwd)"
HOST="${1:?Uso: $0 utente@indirizzo}"

scp "$KIT/overlay/usr/share/backgrounds/celestite/celestite-phone.png" "$HOST:/tmp/celestite-phone.png"
ssh "$HOST" 'sudo mkdir -p /usr/share/backgrounds/celestite &&
  sudo mv /tmp/celestite-phone.png /usr/share/backgrounds/celestite/ &&
  gsettings set org.gnome.desktop.background picture-uri file:///usr/share/backgrounds/celestite/celestite-phone.png &&
  gsettings set org.gnome.desktop.background picture-uri-dark file:///usr/share/backgrounds/celestite/celestite-phone.png &&
  gsettings set org.gnome.desktop.screensaver picture-uri file:///usr/share/backgrounds/celestite/celestite-phone.png &&
  sudo sed -i "s/^PRETTY_NAME=.*/PRETTY_NAME=\"Celestite OS 1.0\"/" /etc/os-release'
echo "Fatto: riavvia il telefono."
