# x86_64 (QEMU amd64)

Cheip OS para PC x86_64: postmarketOS `qemu-amd64` com a `cheip-shell`
compilada do fork (o repo OTA do Cheip só publica armv7 e aarch64).

## O que funciona

- Boot UEFI (OVMF) completo, OpenRC, rede (virtio-net + DHCP) e SSH.
- Cheip OS: a tela de boas-vindas aparece no virtio-vga (renderer
  software).

## O que falta / problemas conhecidos

- O primeiro start da shell no boot pode ficar com a tela preta; reiniciar
  a sessão mostra a interface:

  ```sh
  ssh -p 2224 cheip@127.0.0.1
  pkill -f /usr/bin/cheip-shell
  nohup /usr/libexec/cheip/cheip-session >/tmp/cs.log 2>&1 &
  ```

- GPU acelerada depende do host (llvmpipe por padrão), áudio, modem,
  câmera, Wi-Fi, bluetooth, bateria e suspensão.

## Rodar

```sh
./run.sh cheip-qemu-amd64.img
```

Precisa de `qemu-system-x86_64` e do OVMF (`apt install ovmf` no Ubuntu).
Obs.: neste celular só estão instalados o QEMU aarch64 e arm, então para
rodar a imagem x86 aqui é preciso instalar `qemu-system-x86` antes.
