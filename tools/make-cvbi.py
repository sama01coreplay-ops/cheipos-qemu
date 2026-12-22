#!/usr/bin/env python3
"""Gera um .cvbi (pacote de VM do Vectras) a partir de um JSON de config e arquivos.

Uso: make-cvbi.py <rom-data.json> <saida.cvbi> <arquivo>...
Os arquivos entram no zip com o nome base e devem ser referenciados no JSON
(disk em "drive", kernel/initrd no campo "qemu" via marca de caminho).
"""
import json
import os
import sys
import zipfile

VM_PATH_MARK = "OhnoIjustrealizeditsmidnightandIstillhavetodothis"


def main():
    config_path, out_path = sys.argv[1], sys.argv[2]
    files = sys.argv[3:]
    with open(config_path, encoding="utf-8") as f:
        config = json.load(f)
    with zipfile.ZipFile(out_path, "w", zipfile.ZIP_DEFLATED, allowZip64=True) as z:
        z.writestr("rom-data.json", json.dumps(config, ensure_ascii=False))
        for path in files:
            z.write(path, os.path.basename(path))
            print("+", os.path.basename(path))
    print(out_path, os.path.getsize(out_path), "bytes")
    print("marca de caminho:", VM_PATH_MARK)


if __name__ == "__main__":
    main()
