#!/bin/sh
# Roda a imagem aarch64 do Cheip OS no QEMU (máquina virt, UEFI).
# Uso: ./run.sh [imagem]
set -e
IMG=${1:-cheip-qemu-aarch64.img}
FW=${AAVMF:-/usr/share/AAVMF}
[ -f "$FW/AAVMF_CODE.fd" ] || { echo "AAVMF não encontrado em $FW (apt install qemu-efi-aarch64)"; exit 1; }
VARS=$(mktemp /tmp/cheip-vars.XXXX.fd)
cp "$FW/AAVMF_VARS.fd" "$VARS"
exec qemu-system-aarch64 -M virt -cpu cortex-a57 -smp 4 -m 1024 \
	-drive if=pflash,format=raw,readonly=on,file="$FW/AAVMF_CODE.fd" \
	-drive if=pflash,format=raw,file="$VARS" \
	-drive file="$IMG",format=raw,if=virtio \
	-device virtio-gpu-pci -device virtio-tablet-pci -device virtio-keyboard-pci \
	-netdev user,id=net,hostfwd=tcp:127.0.0.1:2222-:22 -device virtio-net-pci,netdev=net \
	-vnc :0
