#!/bin/bash
# Celestite OS per PC: ISO avviabile (BIOS + UEFI) con Debian live-build.
# Da lanciare su Debian/Ubuntu con internet:
#   sudo ./build-pc.sh            -> PC a 64 bit (quasi tutti i PC dal 2005 in poi)
#   sudo ARCH=i386 ./build-pc.sh  -> PC vecchi a 32 bit (solo BIOS, richiede CPU con PAE)
# NOTA: non provato dal creatore, può servire qualche ritocco.
set -euo pipefail

KIT="$(cd "$(dirname "$0")" && pwd)"
WORK="${WORK:-$KIT/build-pc}"
ARCH="${ARCH:-amd64}"

if [ "$(id -u)" -ne 0 ]; then echo "Esegui con sudo."; exit 1; fi
apt-get update
apt-get install -y live-build debootstrap xorriso squashfs-tools grub-pc-bin grub-efi-amd64-bin mtools

if [ "$ARCH" = "i386" ]; then BOOT="grub-pc"; KERNEL="linux-image-686-pae"; else BOOT="grub-pc,grub-efi"; KERNEL="linux-image-amd64"; fi

rm -rf "$WORK" && mkdir -p "$WORK" && cd "$WORK"

lb config \
  --distribution bookworm \
  --architectures "$ARCH" \
  --binary-images iso-hybrid \
  --bootloaders "$BOOT" \
  --debian-installer none \
  --iso-application "Celestite OS" \
  --iso-volume "CELESTITE_OS" \
  --bootappend-live "boot=live components quiet splash" \
  --archive-areas "main contrib non-free-firmware"

# Pacchetti: desktop XFCE, Plymouth (animazione di avvio), Calamares (Install to HDD) + app da telefono
mkdir -p config/package-lists
cat > config/package-lists/celestite.list.chroot <<EOF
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
firmware-linux-nonfree
firmware-iwlwifi
firmware-realtek
firmware-atheros
EOF
cat "$KIT/packages/apps.list" >> config/package-lists/celestite.list.chroot

# File di sistema: cursore, wallpaper, tema Plymouth, autostart installer
mkdir -p config/includes.chroot
cp -a "$KIT/overlay/." config/includes.chroot/

# Alias del cursore (collegamenti simbolici creati qui, perché Windows/GitHub web li perdono)
CUR=config/includes.chroot/usr/share/icons/CelestiteCursor/cursors
for a in default arrow top_left_arrow left_arrow context-menu help question_arrow pointer hand1 hand2 \
         pointing_hand wait watch progress left_ptr_watch crosshair cross move fleur grab grabbing \
         size_all not-allowed sb_h_double_arrow sb_v_double_arrow ew-resize ns-resize nwse-resize nesw-resize; do
  ln -sf left_ptr "$CUR/$a"
done
for a in text ibeam; do ln -sf xterm "$CUR/$a"; done

# Tema GRUB + menu (con voce "Install to HDD")
for b in grub-pc grub-efi; do
  mkdir -p "config/bootloaders/$b/live-theme"
  cp -a "$KIT/grub-theme/celestite/." "config/bootloaders/$b/live-theme/"
  cp "$KIT/bootloaders/grub-pc/grub.cfg" "config/bootloaders/$b/grub.cfg"
done

# Hook nel chroot: attiva Plymouth "celestite" e il nome del sistema
mkdir -p config/hooks/normal
cat > config/hooks/normal/9000-celestite.hook.chroot <<'EOF'
#!/bin/sh
set -e
chmod +x /usr/local/bin/celestite-installer
plymouth-set-default-theme celestite
update-initramfs -u
echo 'GRUB_THEME="/boot/grub/live-theme/theme.txt"' >> /etc/default/grub
echo 'GRUB_DISTRIBUTOR="Celestite OS"' >> /etc/default/grub
sed -i 's/^PRETTY_NAME=.*/PRETTY_NAME="Celestite OS 1.0"/' /etc/os-release || true
EOF

lb build

OUT="celestite-os-pc-$ARCH"
cp -v live-image-*.hybrid.iso "$KIT/$OUT.iso"
cp -v live-image-*.hybrid.iso "$KIT/$OUT.img"   # stessa immagine ibrida, usabile come disco grezzo
echo "Fatto: $KIT/$OUT.iso e $KIT/$OUT.img"
echo "VM:  qemu-system-x86_64 -m 4G -cdrom $OUT.iso -enable-kvm"
echo "USB: sudo dd if=$OUT.img of=/dev/sdX bs=4M status=progress conv=fsync   (sostituisci sdX: cancella il disco!)"
