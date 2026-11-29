# Celestite OS — kit di costruzione (UI Nebula)

Tre versioni, stesso tema (logo cristallo, nebulosa, animazione di avvio, cursore Celestite):

| Versione | Base | Dispositivi | Script |
|---|---|---|---|
| **PC** | Debian + XFCE, GRUB con "Install to HDD" (Calamares) | PC a 64 bit (BIOS/UEFI) e vecchi PC a 32 bit con PAE | `sudo ./build-pc.sh` (o `ARCH=i386`) |
| **Raspberry Pi** | Raspberry Pi OS (pi-gen) + XFCE | `armhf` (32 bit): tutti i Raspberry. `arm64` (64 bit): Pi 3, 4, 400, 5, Zero 2 | `./raspberry/build-raspberry.sh armhf` |
| **Telefono** | postmarketOS + Phosh | Solo telefoni supportati da postmarketOS (niente iPhone) | `./phone/build-phone.sh` |

## App incluse ("tutto quello che ha un telefono")
Chiamate/SMS/dati (ModemManager, dove c'è un modem), Wi-Fi, Bluetooth, contatti, calendario, posta, fotocamera,
foto, video, musica, mappe e GPS, meteo, sensori, impronta digitale, NFC, calcolatrice, orologio/sveglia, note,
lettore PDF, Office, store di app (Flatpak), tastiera su schermo, stampa. Vedi `packages/apps.list`.
Le funzioni che usano hardware (modem, fotocamera, GPS, sensori) funzionano solo se quel dispositivo ha i driver.
Non girano le app Android né il Play Store.

## Contenuto
- `packages/apps.list` — elenco app condiviso da PC e Raspberry; `phone/apps-alpine.txt` per il telefono.
- `bootloaders/grub-pc/grub.cfg`, `grub-theme/celestite/` — menu GRUB con "Install to HDD".
- `overlay/` — tema Plymouth (animazione di avvio dalla GIF), cursore `CelestiteCursor`, wallpaper, impostazioni.
- `.github/workflows/` — compilano PC e Raspberry su GitHub Actions (Actions → Run workflow).
- `preview/cursor_preview.png` — anteprima del cursore.

## Stato
Nessuna build è stata provata (l'ambiente di creazione non ha rete, GRUB, Docker né QEMU). Se una build segnala un pacchetto
inesistente, togli quella riga dall'elenco; mandami l'errore e lo correggo.
