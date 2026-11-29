#!/bin/bash
# Celestite OS per telefono: basato su postmarketOS (Linux per telefoni) con interfaccia Phosh.
# Funziona SOLO sui telefoni supportati da postmarketOS (nessun iPhone):
#   https://wiki.postmarketos.org/wiki/Devices
# ATTENZIONE: per installarlo di solito si sblocca il bootloader del telefono: perdi i dati e la garanzia,
# e se sbagli puoi bloccare il telefono. Prova prima su un telefono vecchio che non ti serve.
# NOTA: non provato dal creatore.
set -euo pipefail

KIT="$(cd "$(dirname "$0")/.." && pwd)"

if ! command -v pmbootstrap >/dev/null; then
  echo "Installa pmbootstrap: https://wiki.postmarketos.org/wiki/Pmbootstrap"
  exit 1
fi

echo ">> Quando pmbootstrap lo chiede scegli: il tuo telefono come 'device' e 'phosh' come interfaccia (UI)."
pmbootstrap init

APPS="$(grep -v '^#' "$KIT/phone/apps-alpine.txt" | grep -v '^$' | tr '\n' ',' | sed 's/,$//')"
pmbootstrap install --add "$APPS"

echo
echo ">> Immagine pronta. Per scriverla sul telefono segui la pagina del tuo modello sul wiki di postmarketOS"
echo "   (di solito: pmbootstrap flasher flash_rootfs, oppure copiare l'immagine su scheda SD)."
echo ">> Dopo il primo avvio applica il tema Celestite: ./phone/celestite-apply.sh <utente>@172.16.42.1"
