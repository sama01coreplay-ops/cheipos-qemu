# Recovery

Tudo que era local foi publicado nos releases do repo e apagado do celular em 22/12/2026.

- [v1](https://github.com/sama01coreplay-ops/cheipos-qemu/releases/tag/v1) - imagens Cheip OS/QEMU, CVBIs, kernel armv7, telas e logs
- [outbox-2026-12-22](https://github.com/sama01coreplay-ops/cheipos-qemu/releases/tag/outbox-2026-12-22) - backup dos demais arquivos do outbox

## Juntar arquivos partidos (1.5 GiB por parte)

```sh
cat CheipOS-aarch64.cvbi.part* > CheipOS-aarch64.cvbi
cat cheip-qemu-aarch64-waydroid.img.zst.part* > cheip-qemu-aarch64-waydroid.img.zst
```

## sha256 dos arquivos originais

```
389917b5b3109d6682840b3a3c99b6961c5b3b0b3124e2ff9b3f7d97ee9607b0  ./AEmulator32-0.0.0.3.22-a32-debug.apk
a442e5eea63e099fe0c27ee2722a9e191ef7592545a3bf6e7a8598177fc776bb  ./AEmulator32-0.0.0.3.22-a32-signed.apk
ee788fd9143afde3739717ce855a32c9d76a1e24e08bd09c66df69b9b8d43c10  ./CheipOS-aarch64.cvbi
521d1663476401453770e55812d6a26d36fd19de06cbbb5d18b19b08e369ae21  ./CheipOS-armv7.cvbi
21cbb019e38370336dc3b63ca728736ac8ff2145506a922b44aef12158d9168c  ./LabVm-0.1.0-debug.apk
a1883436c2ca93f656076626ffc05862130055ceaea2fced385aeb61499c805d  ./PhoshOS-apks.zip
2ffed5ecf0c697d874386ddcdb256a7398f02c155e0ec58599050f72908c1329  ./Qu1ck7R0ot-debug.apk
2f816b688ebf376e4f3271f9fd7ca5d82345da85a08c2d76cdf68c0e968c2c5a  ./TryPostMarketOS-0.1.0-debug.apk
54c8a6adb6c39e0ac164a9ff31a10652e23d9725b02e34bf0274ebc7cebf328c  ./TryPostMarketOS-0.1.1-debug.apk
f302fb17704a4f105d11c8e53f6b304e777307dfd50e484eb875cc98ca43d8b5  ./TryPostMarketOS-0.1.2-debug.apk
996f173395bbf663612eec1e11fe6b718b407db009cedd5c73fade64b4a8b0d2  ./TryPostMarketOS-0.1.3-debug.apk
44fad4b242a1978df703e9561d1851edb7414b5f2f106cf31d8268f358f64cd6  ./cheip-qemu-aarch64-tela.png
05713dbacb00cfa92e8cad1581147b0f1349f6ee14c97d122440aff36011bd53  ./cheip-qemu-aarch64-tela2.png
951ba63d6077e0702f0205a8381066b289ecb30e304498fadfcdf2f557ea3ae5  ./cheip-qemu-aarch64-waydroid.img.zst
451cb6eae6e1f7c7b3d18041edc9fc8b52e1ae01671d1c62bdae161d66642681  ./cheip-qemu-aarch64.img.zst
49cb38b2abec73670ed01972361e5abf67135647b65a72b9f99465a2d0ba4439  ./cheip-qemu-amd64.img.zst
05713dbacb00cfa92e8cad1581147b0f1349f6ee14c97d122440aff36011bd53  ./cheip-qemu-armv7-tela.png
6529f1c0931a554c7d9b95dbc8a98401201d581ca8843cddced60e33d5469ea8  ./cheip-qemu-armv7.img.zst
c6da2b5ef7798158652a203f17cc78e04058c0147bd2eeea20aca2d1f0bf1820  ./cheip-qemu-x86_64-tela.png
9106ad74eaa84c23cde0f516486fc67e53b40f7f9615bf26080753fe14891538  ./initramfs-cheip-armv7
6a7ec8022162cc1b28ced69f1e31e46f42e19f4165180a4d9ea56253e7a8c4d5  ./serial-arm.log
42232c716d0c1705725630cd2ccad3b2c2de228bb11d56368091523369a03685  ./serial-x86.log
d4434ae2b924b4f8ed7b835ff648934530a4cfd81ecf594c00a72932c3d892b0  ./serial.log
ff862ff872afff3b4ce81ffb5ea60b9d446d67baeacf7efc080e3e1e4fb4abba  ./shizuku-next-arm32-debug.apk
0edadc62cdba4141eaf913469ca9a6799fda84787d3e7bdd0c930afe24fa73ff  ./startly-arm32-debug.apk
c437ca172fc07e8fa1184e7c7801d78d5d6cc6838874ec529bd321b1d010fe83  ./sukko-port-min26-debug.apk
c6da2b5ef7798158652a203f17cc78e04058c0147bd2eeea20aca2d1f0bf1820  ./test-cp.png
f41a8b93957e0b794df75e36d7b34cb7220eb51f25a94693d99ee409782b6138  ./vectras-vm-github-arm64-v8a-157.apk
c9e7576efafe74a2681ef2aafee5046b23f8b7c203b3ba85f9ccbf80deed91c0  ./vectras-vm-github-armeabi-v7a-157.apk
8c7487cc51cf28efd17004b5919d8e9a7a00758f3edc491e072c07f3c41b8105  ./zImage
```

## sha256 das partes

```
814b5c7d80674561666047ac012cb2a0aa606aa1cf9e9ab43c9d114579d0935b  /tmp/pub/CheipOS-aarch64.cvbi.part00
b012c71ac327cf4ea872eb79d43a7a18c80f47f1f6f561722eac2b3f4f873531  /tmp/pub/CheipOS-aarch64.cvbi.part01
0012354958d3b5bbaa2f17f61c2f12c8949e148d992f5344965f848ad8354f3b  /tmp/pub/cheip-qemu-aarch64-waydroid.img.zst.part00
1b38a88108279350fb15c62e3a025c1e76bfa7ff6e193bbf91816312b5ee58ac  /tmp/pub/cheip-qemu-aarch64-waydroid.img.zst.part01
```
