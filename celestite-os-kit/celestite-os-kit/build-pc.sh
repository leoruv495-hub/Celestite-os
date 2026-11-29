#!/bin/bash
# Celestite OS per PC: ISO avviabile (BIOS + UEFI) con Debian live-build.
# Da lanciare su Debian (consigliato) o Ubuntu con internet:
#   sudo ./build-pc.sh            -> PC a 64 bit
#   sudo ARCH=i386 ./build-pc.sh  -> vecchi PC a 32 bit (solo BIOS, CPU con PAE)
# Versione "robusta": salta i pacchetti inesistenti, riprova se la rete cade, salva sempre build.log.
set -euo pipefail

KIT="$(cd "$(dirname "$0")" && pwd)"
WORK="${WORK:-$KIT/build-pc}"
ARCH="${ARCH:-amd64}"
LITE="${LITE:-0}"   # LITE=1 -> versione leggera per emulatori come v86 (usa ARCH=i386)
LOG="$KIT/build.log"
: > "$LOG"
exec > >(tee -a "$LOG") 2>&1

if [ "$(id -u)" -ne 0 ]; then echo "Esegui con sudo."; exit 1; fi

export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y live-build debootstrap xorriso squashfs-tools grub-pc-bin grub-efi-amd64-bin mtools \
  debian-archive-keyring ca-certificates

if [ "$ARCH" = "i386" ]; then
  BOOT="grub-pc"
  if [ "$LITE" = "1" ]; then KERNEL="linux-image-686"; else KERNEL="linux-image-686-pae"; fi   # 686 senza PAE: serve a v86
else
  BOOT="grub-pc,grub-efi"; KERNEL="linux-image-amd64"
fi
if [ "$LITE" = "1" ]; then APPEND="boot=live components"; else APPEND="boot=live components quiet splash"; fi

# Tiene solo i pacchetti che esistono davvero
filter_pkgs() {
  while read -r p; do
    case "$p" in ""|"#"*) continue ;; esac
    if apt-cache show "$p" >/dev/null 2>&1; then echo "$p"; else echo "SALTATO (pacchetto non trovato): $p" >&2; fi
  done
}

rm -rf "$WORK" && mkdir -p "$WORK" && cd "$WORK"

lb config \
  --distribution bookworm \
  --architectures "$ARCH" \
  --binary-images iso-hybrid \
  --bootloaders "$BOOT" \
  --debian-installer none \
  --iso-application "Celestite OS" \
  --iso-volume "CELESTITE_OS" \
  --bootappend-live "$APPEND" \
  --archive-areas "main contrib non-free-firmware"

mkdir -p config/package-lists
if [ "$LITE" = "1" ]; then
cat > config/package-lists/celestite.list.chroot <<EOF
$KERNEL
live-boot
live-config
xserver-xorg-core
xserver-xorg-video-fbdev
xserver-xorg-input-libinput
xinit
openbox
tint2
xterm
pcmanfm
feh
EOF
else
{
  cat <<EOF
task-xfce-desktop
lightdm
plymouth
plymouth-themes
calamares
calamares-settings-debian
firefox-esr
xfce4-terminal
live-boot
live-config
$KERNEL
firmware-linux-free
firmware-iwlwifi
firmware-realtek
firmware-atheros
EOF
  filter_pkgs < "$KIT/packages/apps.list"
} > config/package-lists/celestite.list.chroot
fi
echo "== Pacchetti scelti =="; cat config/package-lists/celestite.list.chroot

# File di sistema: cursore, wallpaper, tema Plymouth, autostart installer
mkdir -p config/includes.chroot
cp -a "$KIT/overlay/." config/includes.chroot/

if [ "$LITE" = "1" ]; then
  # Desktop leggero: Openbox + barra tint2 + sfondo Celestite, avvio automatico su tty1
  mkdir -p config/includes.chroot/etc/xdg/openbox config/includes.chroot/etc/profile.d config/includes.chroot/etc/skel
  cat > config/includes.chroot/etc/xdg/openbox/autostart <<'EOF'
feh --bg-fill /usr/share/backgrounds/celestite/celestite-desktop.png &
tint2 &
EOF
  echo 'exec openbox-session' > config/includes.chroot/etc/skel/.xinitrc
  cat > config/includes.chroot/etc/profile.d/celestite-startx.sh <<'EOF'
if [ -z "$DISPLAY" ] && [ "$(tty)" = "/dev/tty1" ]; then exec startx; fi
EOF
fi

# Alias del cursore (collegamenti simbolici creati qui, perché Windows/GitHub web li perdono)
CUR=config/includes.chroot/usr/share/icons/CelestiteCursor/cursors
if [ -d "$CUR" ]; then
  for a in default arrow top_left_arrow left_arrow context-menu help question_arrow pointer hand1 hand2 \
           pointing_hand wait watch progress left_ptr_watch crosshair cross move fleur grab grabbing \
           size_all not-allowed sb_h_double_arrow sb_v_double_arrow ew-resize ns-resize nwse-resize nesw-resize; do
    ln -sf left_ptr "$CUR/$a" || true
  done
  for a in text ibeam; do ln -sf xterm "$CUR/$a" || true; done
fi

# Tema GRUB + menu (con voce "Install to HDD")
for b in grub-pc grub-efi; do
  mkdir -p "config/bootloaders/$b/live-theme"
  cp -a "$KIT/grub-theme/celestite/." "config/bootloaders/$b/live-theme/" || true
  cp "$KIT/bootloaders/grub-pc/grub.cfg" "config/bootloaders/$b/grub.cfg"
done

# Hook nel chroot: passaggi facoltativi, non fermano mai la build
mkdir -p config/hooks/normal
cat > config/hooks/normal/9000-celestite.hook.chroot <<'EOF'
#!/bin/sh
chmod +x /usr/local/bin/celestite-installer || true
plymouth-set-default-theme celestite || true
update-initramfs -u || true
echo 'GRUB_THEME="/boot/grub/live-theme/theme.txt"' >> /etc/default/grub || true
echo 'GRUB_DISTRIBUTOR="Celestite OS"' >> /etc/default/grub || true
sed -i 's/^PRETTY_NAME=.*/PRETTY_NAME="Celestite OS 1.0"/' /etc/os-release || true
exit 0
EOF

# Build, con un nuovo tentativo se si interrompe (di solito per la rete)
lb build || { echo "== Primo tentativo fallito: riprovo =="; sleep 20; lb build; }

OUT="celestite-os-pc-$ARCH"
if [ "$LITE" = "1" ]; then OUT="$OUT-lite"; fi
cp -v live-image-*.hybrid.iso "$KIT/$OUT.iso"
cp -v live-image-*.hybrid.iso "$KIT/$OUT.img"
echo "Fatto: $KIT/$OUT.iso e $KIT/$OUT.img"
