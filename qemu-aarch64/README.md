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

## Waydroid

O kernel do postmarketOS `qemu-aarch64` já tem o binder embutido
(`CONFIG_ANDROID_BINDER_IPC=y`, `/dev/binder` aparece no boot). A imagem tem:

- `waydroid-container` habilitado no boot (openrc);
- imagens do Android baixadas com `waydroid init` (system.img e vendor.img
  lineage-20 arm64, tipo MAINLINE, em `/var/lib/waydroid/images`);
- sessão iniciada com sucesso no teste (`waydroid status`: Session e
  Container RUNNING).

Para abrir os apps Android no Cheip OS: com a sessão do shell rodando,
`XDG_RUNTIME_DIR=/run/user/10000 WAYLAND_DISPLAY=wayland-1 waydroid session start`.
Sem compositor Wayland a sessão não sobe (erro do waydroid), então rode de
dentro da sessão do Cheip.

Aviso: o boot completo do Android dentro do QEMU (TCG) é MUITO lento; a
sessão sobe mas o sistema Android pode levar bastante tempo para terminar de
bootar.

## Login sem senha

`root` e `cheip` ficam com senha vazia (é uma imagem de teste no QEMU): o
login pede o usuário mas aceita senha em branco. O SSH continua aceitando
somente chave pública.

## Rodar

```sh
./run.sh caminho/para/cheip-qemu-aarch64.img
```

Precisa de `qemu-system-aarch64` e do firmware `AAVMF`
(`apt install qemu-efi-aarch64` no Ubuntu; no Alpine
`qemu-system-aarch64 qemu-hw-display-virtio-gpu-pci`).
A tela sai por VNC em `:0` (`-vnc :0`), o console no terminal e o SSH em
`127.0.0.1:2222` (usuário `cheip`, senha vazia (login sem senha)).
