#!/bin/bash
# Monta a imagem x86_64 do Cheip OS (UEFI) a partir do rootfs do pmbootstrap,
# sem loop: o ext4 é escrito direto no offset da partição.
set -e
export PATH=$HOME/.local/bin:$PATH
W=$HOME/.local/var/pmbootstrap
R=$W/chroot_rootfs_qemu-amd64
O=$HOME/qemu-amd64
ST=$O/rootfs-stage
IMG=$O/cheip-qemu-amd64.img
mkdir -p "$O"
pmbootstrap shutdown >/dev/null 2>&1 || true
U=$(sudo awk -F: '/^cheip:/{print $3":"$4}' "$R/etc/passwd")
sudo rm -rf "$R/home/cheip/.ssh"
sudo install -D -m 700 -o "${U%:*}" -g "${U#*:}" -d "$R/home/cheip/.ssh"
sudo install -D -m 600 -o "${U%:*}" -g "${U#*:}" "$HOME/.ssh/id_ed25519.pub" "$R/home/cheip/.ssh/authorized_keys"
sudo rm -rf "$ST"
mkdir -p "$ST"
sudo rsync -aHAX --one-file-system "$R"/ "$ST"/
rm -f "$O/boot.fat"
truncate -s 512M "$O/boot.fat"
mkfs.fat -F 32 -n pmOS_boot "$O/boot.fat" >/dev/null 2>&1
mcopy -s -i "$O/boot.fat" "$ST"/boot/* ::/
sudo cp "$ST/boot/vmlinuz" "$ST/boot/initramfs" "$O/"
sudo chown codespace: "$O/vmlinuz" "$O/initramfs"
rm -f "$IMG"
truncate -s 4G "$IMG"
parted -s "$IMG" mklabel gpt \
	mkpart pmOS_boot fat32 1MiB 513MiB mkpart pmOS_root ext4 513MiB 100%
sudo mke2fs -q -t ext4 -L pmOS_root -d "$ST" -E offset=$((513*1024*1024)) "$IMG" 3500M
dd if="$O/boot.fat" of="$IMG" bs=1M seek=1 conv=notrunc status=none
sudo rm -rf "$ST"
rm -f "$O/boot.fat"
ls -lh "$O"
echo X86_IMAGE_OK
