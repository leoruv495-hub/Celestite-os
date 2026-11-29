#!/bin/bash -e
# Copia tema, wallpaper, cursore e animazione di avvio nell'immagine

cp -a files/. "${ROOTFS_DIR}/"

# Alias del cursore
CUR="${ROOTFS_DIR}/usr/share/icons/CelestiteCursor/cursors"
for a in default arrow top_left_arrow left_arrow context-menu help question_arrow pointer hand1 hand2 \
         pointing_hand wait watch progress left_ptr_watch crosshair cross move fleur grab grabbing \
         size_all not-allowed sb_h_double_arrow sb_v_double_arrow ew-resize ns-resize nwse-resize nesw-resize; do
  ln -sf left_ptr "$CUR/$a"
done
for a in text ibeam; do ln -sf xterm "$CUR/$a"; done

chmod +x "${ROOTFS_DIR}/usr/local/bin/celestite-installer" || true
rm -f "${ROOTFS_DIR}/etc/xdg/autostart/celestite-installer.desktop"   # su Raspberry l'installer non serve

on_chroot << EOF
plymouth-set-default-theme celestite || true
update-initramfs -u || true
sed -i 's/^PRETTY_NAME=.*/PRETTY_NAME="Celestite OS 1.0"/' /etc/os-release || true
EOF

# Animazione di avvio visibile (best effort: il percorso di cmdline.txt cambia tra le versioni)
for f in "${ROOTFS_DIR}/boot/firmware/cmdline.txt" "${ROOTFS_DIR}/boot/cmdline.txt"; do
  [ -f "$f" ] && sed -i 's/$/ quiet splash plymouth.ignore-serial-consoles/' "$f" || true
done
