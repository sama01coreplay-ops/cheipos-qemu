# Como as imagens foram montadas

Tudo foi feito num GitHub Codespaces (Ubuntu 24.04, x86_64, 4 vCPU, 16 GB,
32 GB de disco) criado no fork `sama01coreplay-ops/cheip-os`, porque este
celular não tem KVM nem loop devices para montar as imagens.

## aarch64

```sh
git clone --depth 1 https://gitlab.nura.eco/nura/pmbootstrap.git ~/pmbootstrap
ln -sf ~/pmbootstrap/pmbootstrap.py ~/.local/bin/pmbootstrap
yes "" | pmbootstrap init          # device qemu-aarch64 depois
pmbootstrap config device qemu-aarch64
pmbootstrap config service_manager openrc
pmbootstrap config build_pkgs_on_install False
pmbootstrap install --no-image --password 147147
```

Depois do rootfs (`~/.local/var/pmbootstrap/chroot_rootfs_qemu-aarch64`):

- repo OTA do Cheip adicionado em `/etc/apk/repositories` e a chave
  `keys/cheip-os.rsa.pub` copiada para `/etc/apk/keys`;
- `apk add postmarketos-ui-cheip` (instala cheip-shell 0.6.40 aarch64 e as
  dependências);
- chave SSH do Codespace em `/home/cheip/.ssh/authorized_keys`;
- serviços pesados do QEMU desligados (`modemmanager`, `bluetooth`,
  `bluealsa`, `swapfile`).

A imagem final (4 GB, GPT, ESP FAT32 `pmOS_boot` + ext4 `pmOS_root`) foi
montada sem loop:

```sh
mke2fs -q -t ext4 -L pmOS_root -d $ROOTFS root.ext4 3500M
truncate -s 512M boot.fat && mkfs.fat -F 32 -n pmOS_boot boot.fat
mcopy -s -i boot.fat $ROOTFS/boot/* ::/
truncate -s 4G cheip-qemu-aarch64.img
parted -s cheip-qemu-aarch64.img mklabel gpt \
  mkpart pmOS_boot fat32 1MiB 513MiB mkpart pmOS_root ext4 513MiB 100%
dd if=boot.fat of=cheip-qemu-aarch64.img bs=1M seek=1 conv=notrunc
dd if=root.ext4 of=cheip-qemu-aarch64.img bs=1M seek=513 conv=notrunc
```

Boot verificado no Codespace com `qemu-system-aarch64 -M virt` e o firmware
AAVMF (pflash), VNC ligado e `screendump` do monitor conferindo a tela de
boas-vindas do Cheip OS.

## armv7 (32-bit)

- O pmaports não tem `device-qemu-armv7` em nenhum canal; base Alpine armv7
  (`alpine-minirootfs-20261128-armv7.tar.gz`).
- Rootfs: `apk.static --arch armv7 --root ... --no-scripts` com Alpine edge
  + repo pmOS armv7 + repo OTA Cheip, instalando `linux-lts`,
  `postmarketos-ui-cheip` (0.6.40 armv7), `openssh`, `dbus` e `openrc`.
- Kernel próprio do linux 7.3.10 (`multi_v7_defconfig` + `ARM_LPAE=Y`,
  `PCI`, `VIRTIO_PCI`, `VIRTIO_MMIO`, `DRM_VIRTIO_GPU`, `VIRTIO_INPUT`,
  `EXT4_FS` embutido) compilado com `gcc-arm-linux-gnueabihf`.
- Initramfs mínimo (`make-initramfs.sh`) com busybox armv7, o `kmod` do
  rootfs e os módulos, que monta `/dev/vda` e faz `switch_root`.
- Ajustes: `/var/lib/cheip/gpu-ui-off` (força o renderer software), doas
  setuid, `/tmp` 1777, dono root nos arquivos do sistema.

## amd64 (x86_64)

```sh
pmbootstrap config device qemu-amd64
cd /workspaces/cheip-os && sh scripts/pmaports-cheip.sh   # UI cheip
pmbootstrap build --arch x86_64 cheip-shell
pmbootstrap build postmarketos-ui-cheip
pmbootstrap install --no-image --password 147147
```

A imagem UEFI de 4 GB foi montada como a aarch64 (`pack-image.sh`), e o
boot verificado no Codespace com `qemu-system-x86_64 -M q35` + OVMF.
