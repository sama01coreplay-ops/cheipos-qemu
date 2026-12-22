#!/bin/sh
# Roda a imagem x86_64 do Cheip OS no QEMU (PC UEFI).
# Uso: ./run.sh [imagem]
set -e
IMG=${1:-cheip-qemu-amd64.img}
FW=${OVMF:-/usr/share/OVMF}
[ -f "$FW/OVMF_CODE_4M.fd" ] || { echo "OVMF não encontrado em $FW (apt install ovmf)"; exit 1; }
VARS=$(mktemp /tmp/cheip-ovmf.XXXX.fd)
cp "$FW/OVMF_VARS_4M.fd" "$VARS"
exec qemu-system-x86_64 -M q35 -cpu max -smp 4 -m 2048 \
	-drive if=pflash,format=raw,readonly=on,file="$FW/OVMF_CODE_4M.fd" \
	-drive if=pflash,format=raw,file="$VARS" \
	-drive file="$IMG",format=raw,if=virtio \
	-device virtio-vga -device virtio-tablet-pci -device virtio-keyboard-pci \
	-netdev user,id=net,hostfwd=tcp:127.0.0.1:2224-:22 \
	-device virtio-net-pci,netdev=net \
	-vnc :2 -serial file:serial-x86.log
