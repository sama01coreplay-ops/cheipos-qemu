# armv7 (32-bit)

Cheip OS armv7 oficial (cheip-shell + postmarketos-ui-cheip 0.6.40, do repo
OTA do Cheip) sobre uma base Alpine armv7 com kernel próprio.

## Por que não postmarketOS?

O postmarketOS/Nura não tem mais nenhum `device-qemu-armv7` (conferido em
`device/main`, `testing`, `community`, `unmaintained` e nos canais
v25.12/v26.06/v26.12), então a base é Alpine armv7 (mesma libc musl).

O kernel é compilado do linux 7.3.10 (`multi_v7_defconfig` + LPAE, PCIe,
virtio-gpu, virtio-input, ext4 embutido), porque o kernel armv7 padrão não
consegue acessar o PCIe do QEMU `virt` sem LPAE.

## O que funciona

- Boot completo, OpenRC, rede (virtio-net + DHCP) e SSH.
- Cheip OS: `/usr/libexec/cheip/cheip-session` desenha a tela de
  boas-vindas no virtio-gpu (renderer software).

## O que falta / problemas conhecidos

- O serviço `cheip-shell` no boot às vezes desenha uma tela preta; reiniciar
  a sessão resolve:

  ```sh
  ssh -p 2223 cheip@127.0.0.1
  pkill -f /usr/bin/cheip-shell
  nohup /usr/libexec/cheip/cheip-session >/tmp/cs.log 2>&1 &
  ```

- GPU acelerada (renderer CPU), áudio, modem, câmera, bateria e suspensão.

## Rodar

```sh
./run.sh cheip-qemu-armv7.img
```

Junto com a imagem vão o `zImage` (kernel) e o `initramfs-cheip-armv7`;
o `run.sh` espera os três na mesma pasta.
