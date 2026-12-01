#!/bin/bash
# fix-boot.sh <arvore-da-iso> — troca a cadeia de boot (etfsboot/efisys/bootmgr/
# bcd/bootfix) pela cadeia legada (Win10/11-RE) guardada em boot-legado/.
#
# ⚠️ OBSOLETO PRA WIM 24H2 (descoberta de campo 01/12/2026, Sparrow v1.1):
# com a cadeia legada o WinPE 24H2 sobe mas o JavaFX abre SEM RENDERIZAR
# (janela azul) — o mesmo wim pela cadeia 24H2 original renderizava normal.
# A correção CERTA do boot 24H2 é gravar a ISO com UDF (genisoimage -udf),
# mantendo o esqueleto 24H2 inteiro (receita atual do sparrow-work/montar-iso.sh).
# Este script fica como registro/laboratório — não usar em build de mídia 24H2.
#
# POR QUÊ (bug de 01/12/2026, ISOs Sparrow/BotBTC "CDBOOT: Couldn't find BOOTMGR"):
# o esqueleto 24H2 (LTSC 2024) tem etfsboot.com/efisys.bin NOVOS que não acham o
# BOOTMGR numa ISO gravada por xorriso/genisoimage — eles esperam a mídia exata
# do oscdimg (UDF bridge da MS). Em BIOS legacy dá "CDBOOT: Couldn't find BOOTMGR"
# (reproduzido no QEMU/SeaBIOS) e em UEFI o efisys trava (OVMF: "Time out").
# A cadeia do Hiren's (boot-legado/, extraída da ISO 1.0.9 que boota no Ventoy
# em campo) funciona nos dois caminhos com as flags xorriso do montar-iso.sh —
# provado no QEMU BIOS + OVMF UEFI em 01/12/2026.
set -euo pipefail
BL="$(cd "$(dirname "$0")" && pwd)/boot-legado"
ARV="$1"
[ -d "$BL/boot" ] || { echo "ERRO: $BL ausente (extraia da ISO Hiren's de referencia)"; exit 1; }
[ -f "$ARV/sources/boot.wim" ] || { echo "ERRO: $ARV nao parece a arvore da ISO"; exit 1; }

cp "$BL/bootmgr" "$BL/bootmgr.efi" "$ARV/"
rm -rf "$ARV/boot" "$ARV/efi"
cp -a "$BL/boot" "$BL/efi" "$ARV/"
rm -f "$ARV/boot.catalog" 2>/dev/null || true
echo "FIX_BOOT_OK (cadeia legada aplicada em $ARV)"
