# QEMU aarch64

Cheip OS real (pacotes oficiais aarch64 0.6.40 do repo OTA) sobre
postmarketOS `qemu-aarch64`, kernel `linux-postmarketos-qemu` 7.3.10.

## O que funciona

- Tela: shell Cheip desenha na tela de boas-vindas (renderer FemtoVG/llvmpipe
  no virtio-gpu).
- Rede (virtio-net, DHCP em 10.0.2.15) e SSH em `127.0.0.1:2222`.
- Serial (`ttyAMA0`) com login.

## O que falta

- Toque de verdade: o `virtio-tablet` entra como ponteiro/libinput.
- GPU acelerada (é llvmpipe, CPU), áudio, modem, câmera, Wi-Fi, bluetooth,
  bateria e suspensão: não existem no QEMU.

## Rodar

```sh
./run.sh caminho/para/cheip-qemu-aarch64.img
```

Precisa de `qemu-system-aarch64` e do firmware `AAVMF`
(`apt install qemu-efi-aarch64` no Ubuntu; no Alpine
`qemu-system-aarch64 qemu-hw-display-virtio-gpu-pci`).
A tela sai por VNC em `:0` (`-vnc :0`), o console no terminal e o SSH em
`127.0.0.1:2222` (usuário `cheip`, senha `147147`).
