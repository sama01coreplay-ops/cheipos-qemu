#!/bin/bash
# Monta a imagem armv7 do Cheip OS para QEMU (M virt).
set -e
A=$HOME/qemu-armv7
mkdir -p "$A"
cd "$A"

ALP=https://dl-cdn.alpinelinux.org/alpine/edge
PMOS=https://mirror.nura.eco/postmarketos/main
OTA=https://cheipstudio-cmyk.github.io/cheip-os/ota/stable
APK=$HOME/.local/var/pmbootstrap/apk.static
MINI=alpine-minirootfs-20261128-armv7.tar.gz

[ -f vmlinuz-lts ] || curl -fLo vmlinuz-lts "$ALP/releases/armv7/netboot/vmlinuz-lts"
[ -f initramfs-lts ] || curl -fLo initramfs-lts "$ALP/releases/armv7/netboot/initramfs-lts"
[ -f "$MINI" ] || curl -fLo "$MINI" "$ALP/releases/armv7/$MINI"

sudo rm -rf root
mkdir root
tar -xzf "$MINI" -C root

"$APK" --arch armv7 --root root --allow-untrusted --no-scripts --no-progress \
	--repository "$ALP/main" --repository "$ALP/community" \
	--repository "$PMOS" --repository "$OTA" \
	add linux-lts postmarketos-ui-cheip openssh dbus openrc > install.log 2>&1 || {
	tail -20 install.log
	exit 1
}

# usuário cheip (uid 10000) no grupo wheel, como no postmarketOS
grep -q '^cheip:' root/etc/passwd || echo 'cheip:x:10000:10000:Cheip:/home/cheip:/bin/ash' >> root/etc/passwd
grep -q '^cheip:' root/etc/group || echo 'cheip:x:10000:' >> root/etc/group
grep -q '^wheel:.*cheip' root/etc/group || sed -i 's/^\(wheel:[^:]*:[^:]*:\).*/\1cheip/' root/etc/group

mkdir -p root/home/cheip
sudo chown 10000:10000 root/home/cheip

# senhas root e cheip: 147147
H=$(openssl passwd -6 147147)
awk -v h="$H" 'BEGIN{FS=OFS=":"} $1=="root"{$2=h} {print}' root/etc/shadow > root/etc/shadow.new
mv root/etc/shadow.new root/etc/shadow
echo "cheip:$H:19000:0:99999:7:::" >> root/etc/shadow

# chaves de host do ssh e chave do usuário
mkdir -p root/etc/ssh
for t in ed25519 rsa; do
	[ -f root/etc/ssh/ssh_host_${t}_key ] || ssh-keygen -q -t $t -N "" -f root/etc/ssh/ssh_host_${t}_key
done
sudo rm -rf root/root/.ssh root/home/cheip/.ssh
sudo install -D -m 700 -o 0 -g 0 -d root/root/.ssh
sudo install -D -m 600 -o 0 -g 0 "$HOME/.ssh/id_ed25519.pub" root/root/.ssh/authorized_keys
sudo install -D -m 700 -o 10000 -g 10000 -d root/home/cheip/.ssh
sudo install -D -m 600 -o 10000 -g 10000 "$HOME/.ssh/id_ed25519.pub" root/home/cheip/.ssh/authorized_keys

# rede, hostname, fstab, serial
echo cheip-armv7 > root/etc/hostname
printf 'auto lo\niface lo inet loopback\n\nauto eth0\niface eth0 inet dhcp\n' > root/etc/network/interfaces
echo '/dev/vda / ext4 defaults 0 0' > root/etc/fstab
grep -q ttyAMA0 root/etc/inittab || echo 'ttyAMA0::respawn:/sbin/getty -L ttyAMA0 115200 vt100' >> root/etc/inittab
sed -i 's/^\(tty1::.*\)/#\1/' root/etc/inittab

# módulos do kernel cedo (eth0, gpu, input)
mkdir -p root/etc/runlevels/boot
ln -sf /etc/init.d/modules root/etc/runlevels/boot/modules

# diagnóstico no console serial depois do boot
mkdir -p root/etc/local.d
printf '#!/bin/sh\n{ echo ===DIAG; ip a; rc-service cheip-shell status; ls /dev/dri; pgrep -a cheip-shell; } > /dev/ttyAMA0 2>&1\n' > root/etc/local.d/diag.start
chmod +x root/etc/local.d/diag.start

# serviços
mkdir -p root/etc/runlevels/default
ln -sf /etc/init.d/local root/etc/runlevels/default/local
for s in sshd networking cheip-shell dbus; do
	[ -e root/etc/init.d/$s ] && ln -sf /etc/init.d/$s root/etc/runlevels/default/$s
done

# módulos do QEMU e permissões do sshd
printf 'virtio_net\nvirtio_gpu\nvirtio_input\n' >> root/etc/modules
sudo mkdir -p root/var/empty
sudo chown 0:0 root/var/empty
sudo chmod 755 root/var/empty
grep -q '^sshd:' root/etc/passwd || echo 'sshd:x:22:22:sshd:/var/empty:/sbin/nologin' >> root/etc/passwd
grep -q '^sshd:' root/etc/group || echo 'sshd:x:22:' >> root/etc/group
mkdir -p root/etc/ssh/sshd_config.d
printf 'PermitRootLogin yes\nPasswordAuthentication yes\n' > root/etc/ssh/sshd_config.d/99-test.conf

# sem GPU: o renderer software desenha no KMS do virtio-gpu
mkdir -p root/var/lib/cheip
touch root/var/lib/cheip/gpu-ui-off

chmod 1777 root/tmp

# dono root nos arquivos do sistema (o apk rodou como usuário do Codespace)
sudo chown -R 0:0 root
sudo chown -R 10000:10000 root/home/cheip
sudo chmod u+s root/usr/bin/doas

# imagem ext4
rm -f cheip-qemu-armv7.ext4
sudo mke2fs -q -t ext4 -L cheip-armv7 -d root cheip-qemu-armv7.ext4 3000M
echo BUILD_OK
