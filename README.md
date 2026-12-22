# Cheip OS no QEMU

As três imagens do Cheip OS real rodando em QEMU, montadas num GitHub
Codespaces:

| Alvo | Base | Shell Cheip | Estado |
|---|---|---|---|
| `qemu-aarch64` | postmarketOS `qemu-aarch64` | oficial 0.6.40 aarch64 (repo OTA) | boota, mostra a tela de boas-vindas e tem o Waydroid inicializado |
| `qemu-armv7` | Alpine armv7 + kernel próprio | oficial 0.6.40 armv7 (repo OTA) | boota, SSH e a interface aparece ao reiniciar a sessão |
| `qemu-amd64` | postmarketOS `qemu-amd64` | compilada do fork (0.6.42) | boota no QEMU e mostra a tela de boas-vindas |

As imagens compactadas (`.zst`) não ficam no git: foram entregues junto no
chat. Cada pasta tem o `README.md` do alvo e o `run.sh` para rodar.

## Rodar

```sh
cd qemu-aarch64
zstd -d cheip-qemu-aarch64.img.zst
./run.sh cheip-qemu-aarch64.img
```

O `run.sh` abre um servidor VNC local (`:0`, `:1` ou `:2` conforme o alvo),
então a tela pode ser vista com qualquer cliente VNC ou noVNC. O console
serial vai para `serial*.log` e o SSH fica em `127.0.0.1:2222` (aarch64),
`2223` (armv7) ou `2224` (amd64), usuário `cheip` (senha vazia nas imagens aarch64/armv7).

## No Vectras VM

Os pacotes `.cvbi` (formato de ROM do Vectras VM) das imagens aarch64 e armv7
estão em `tools/`: importe pelo Vectras (ROM Store > importar `.cvbi`). O
gerador é `tools/make-cvbi.py`, com a config de cada VM em
`tools/cvbi-aarch64.json` e `tools/cvbi-armv7.json`.

```sh
cd tools
python3 make-cvbi.py cvbi-aarch64.json CheipOS-aarch64.cvbi cheip-qemu-aarch64.img
python3 make-cvbi.py cvbi-armv7.json CheipOS-armv7.cvbi \
    cheip-qemu-armv7.img zImage initramfs-cheip-armv7
```

## O que o Cheip OS é

Cheip OS é uma interface de telefone construída sobre postmarketOS:
`cheip-shell` (shell em Rust/Slint desenhando direto em DRM/KMS) mais o
pacote `postmarketos-ui-cheip`. Aqui o mesmo sistema roda numa máquina
virtual QEMU em vez de um telefone.

## Limitações do QEMU

- GPU acelerada não existe: a shell usa o renderer software (ou llvmpipe).
- Sem modem, câmera, Wi-Fi/Bluetooth de telefone, áudio ou bateria; a rede
  é virtio-net (user mode) e há serial e USB.
- O toque vem do `virtio-tablet` (ponteiro absoluto via libinput).
- Em armv7 e amd64 o primeiro start da shell no boot fica com a tela preta
  em alguns casos; reiniciar a sessão mostra a interface (ver cada README).
