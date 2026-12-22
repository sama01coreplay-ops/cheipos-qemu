#!/bin/sh
# Roda a imagem armv7 do Cheip OS no QEMU (máquina virt 32-bit com PCIe).
# Uso: ./run.sh [imagem]
# Precisa do zImage e do initramfs-cheip-armv7 na mesma pasta.
set -e
IMG=${1:-cheip-qemu-armv7.img}
KERN=${KERNEL:-zImage}
INITRD=${INITRAMFS:-initramfs-cheip-armv7}
exec qemu-system-arm -M virt -cpu cortex-a15 -smp 4 -m 1024 \
	-kernel "$KERN" -initrd "$INITRD" \
	-append "root=/dev/vda rw rootwait console=ttyAMA0" \
	-drive file="$IMG",format=raw,if=none,id=hd \
	-device virtio-blk-pci,drive=hd \
	-device virtio-gpu-pci -device virtio-tablet-pci -device virtio-keyboard-pci \
	-netdev user,id=net,hostfwd=tcp:127.0.0.1:2223-:22 \
	-device virtio-net-pci,netdev=net \
	-vnc :1 -serial file:serial-armv7.log
