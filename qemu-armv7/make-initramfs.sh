#!/bin/bash
# Initramfs mínimo para a imagem armv7 do Cheip OS: carrega virtio + ext4
# dos módulos do próprio rootfs e dá switch_root.
set -e
A=$HOME/qemu-armv7
I=$A/irm
KVER=$(basename $(ls -d $A/root/lib/modules/7.* | head -1))
sudo rm -rf "$I"
mkdir -p "$I"/bin "$I"/dev "$I"/proc "$I"/sys "$I"/newroot "$I"/lib/modules
cp "$A/root/bin/busybox" "$I"/bin/busybox
chmod +x "$I"/bin/busybox
mkdir -p "$I"/lib
cp -a "$A"/root/lib/ld-musl-armhf.so.1 "$A"/root/lib/libc.musl-armv7.so.1 "$I"/lib/ 2>/dev/null || true
cp "$A"/root/bin/kmod "$I"/bin/kmod
for l in libzstd.so.1 liblzma.so.5 libz.so.1 libcrypto.so.3; do f=$(find "$A"/root -name "$l" | head -1); [ -n "$f" ] && cp -L "$f" "$I"/lib/; done
sudo cp -r "$A/root/lib/modules/$KVER" "$I/lib/modules/"
sudo find "$I/lib/modules" -name '*.gz' -exec gunzip {} \;
sudo depmod -b "$I" "$KVER" 2>/dev/null || true
cat > "$I/init" <<'EOF'
#!/bin/busybox sh
mkdir -p /sbin /usr/bin /usr/sbin
/bin/busybox --install -s
export PATH=/sbin:/usr/sbin:/bin:/usr/bin
mount -t proc proc /proc
mount -t sysfs sys /sys
mount -t devtmpfs dev /dev
echo DIAG-start
mkdir -p /sbin; ln -sf /bin/kmod /sbin/modprobe; ln -sf /bin/kmod /sbin/insmod
modprobe virtio_mmio; echo DIAG-virtio_mmio=$?
modprobe virtio_pci; echo DIAG-virtio_pci=$?
modprobe virtio_blk; echo DIAG-virtio_blk=$?
modprobe ext4; echo DIAG-ext4=$?
echo DIAG-mounts:; mount
echo DIAG-pci:; ls /sys/bus/pci/devices 2>&1
echo DIAG-dmesg:; dmesg | grep -iE "virtio|vda"
echo DIAG-dev:; ls /dev/vd* 2>&1
echo DIAG-fs:; grep -i ext4 /proc/filesystems
echo DIAG-mod:; grep -E "virtio|ext4|jbd2" /proc/modules
i=0
while [ ! -b /dev/vda ] && [ $i -lt 30 ]; do sleep 1; i=$((i+1)); done
if ! mount -t ext4 -o rw /dev/vda /newroot; then
	echo "FALHA ao montar /dev/vda"
	exec sh
fi
mkdir -p /newroot/dev /newroot/proc /newroot/sys
mount --move /dev /newroot/dev
mount --move /proc /newroot/proc
mount --move /sys /newroot/sys
exec /bin/busybox switch_root /newroot /sbin/init
EOF
chmod +x "$I/init"
cd "$I"
find . | cpio -o -H newc 2>/dev/null | gzip -9 > "$A/initramfs-cheip-armv7"
ls -lh "$A/initramfs-cheip-armv7" "$A/root/boot/vmlinuz-lts"
echo INITRAMFS_OK
