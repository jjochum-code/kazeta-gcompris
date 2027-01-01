#!/bin/bash
# Baut das komplette Stick-Image (KazetaOS + GCompris-Cartridge) direkt aus den offiziellen
# Downloads. Es wird kein USB-Stick und keine installierte Kazeta-Version gebraucht.
#
#   sudo ./build-image.sh <ausgabe-verzeichnis> [download-verzeichnis]
#
# Läuft unter Linux (auch in einer VM, auch auf ARM). Benötigt btrfs-progs, dosfstools,
# e2fsprogs, fdisk, util-linux, curl, gnupg und xz sowie rund 15 GB freien Platz.
#
# Der Ablauf entspricht dem Kazeta-Installer (frzr-bootstrap + frzr-deploy), nur mit fester
# Partitionsgröße und einer zusätzlichen Cartridge-Partition.
set -euo pipefail

KAZETA_RELEASE=2026-0_c282968
KAZETA_SHA256=c96fc55e818e0e6e958fedee4aa0db7c28b1543a624d7c029d2d1e2b4ab6309e
KAZETA_FILE="kazeta-${KAZETA_RELEASE}.img.tar.xz"
KAZETA_URL="https://github.com/kazetaos/kazeta/releases/download/${KAZETA_RELEASE}/${KAZETA_FILE}"
UPDATE_SOURCE="kazetaos/kazeta"

OUT=${1:?Ausgabeverzeichnis angeben}
HERE=$(cd "$(dirname "$0")" && pwd)
[ "$(id -u)" = 0 ] || { echo "Bitte als root starten"; exit 1; }
mkdir -p "$OUT"; OUT=$(cd "$OUT" && pwd)
DL=${2:-$OUT/downloads}; mkdir -p "$DL"; DL=$(cd "$DL" && pwd)
IMG="$OUT/kazeta-gcompris.img"
NAME="kazeta-${KAZETA_RELEASE}"

MNT=$(mktemp -d); L=
cleanup() {
  umount "$MNT/boot" 2>/dev/null || true; umount "$MNT" 2>/dev/null || true
  [ -z "$L" ] || losetup -d "$L" 2>/dev/null || true
  rmdir "$MNT" 2>/dev/null || true
}
trap cleanup EXIT

echo ">> 1/6 Kazeta-Systemimage laden und prüfen"
[ -f "$DL/$KAZETA_FILE" ] || curl -f#L -o "$DL/$KAZETA_FILE" "$KAZETA_URL"
echo "$KAZETA_SHA256  $DL/$KAZETA_FILE" | sha256sum -c -

echo ">> 2/6 Partitionen anlegen (1 GiB EFI, 24 GiB Kazeta, 4 GiB Cartridge)"
rm -f "$IMG"; truncate -s $((29 * 1024 + 2))M "$IMG"
sfdisk -q "$IMG" <<P
label: gpt
start=1MiB, size=1GiB, type=uefi
size=24GiB, type=linux
size=4GiB, type=linux, name=gcompris
P
L=$(losetup -fP --show "$IMG"); udevadm settle
mkfs.vfat -F 32 -n frzr_efi "${L}p1" >/dev/null
mkfs.btrfs -q -f -L frzr_root "${L}p2"
mkfs.ext4 -q -F -L gcompris "${L}p3"

echo ">> 3/6 KazetaOS einspielen"
mount -o nodatacow "${L}p2" "$MNT"
btrfs subvolume create "$MNT/var" >/dev/null
btrfs subvolume create "$MNT/home" >/dev/null
mkdir -p "$MNT"/{boot,etc,.etc,deployments,home/gamer,var/kazeta}
chown 1000:1000 "$MNT/home/gamer" "$MNT/var/kazeta"
mount "${L}p1" "$MNT/boot"
tar -xOf "$DL/$KAZETA_FILE" | btrfs receive --quiet "$MNT/deployments"
SUBVOL="$MNT/deployments/$NAME"
[ -d "$SUBVOL/usr" ] || { echo "Unerwarteter Inhalt im Systemimage:"; ls "$MNT/deployments"; exit 1; }
echo "$UPDATE_SOURCE" > "$MNT/source"

echo ">> 4/6 Bootloader einrichten"
mkdir -p "$MNT/boot/$NAME" "$MNT/boot/loader/entries" "$MNT/boot/EFI/"{systemd,BOOT}
cp "$SUBVOL/usr/lib/systemd/boot/efi/systemd-bootx64.efi" "$MNT/boot/EFI/systemd/systemd-bootx64.efi"
cp "$SUBVOL/usr/lib/systemd/boot/efi/systemd-bootx64.efi" "$MNT/boot/EFI/BOOT/BOOTX64.EFI"
cp "$SUBVOL/boot/vmlinuz-linux" "$SUBVOL/boot/initramfs-linux.img" "$MNT/boot/$NAME/"
{
  echo "title $NAME"
  echo "linux /$NAME/vmlinuz-linux"
  for u in amd-ucode intel-ucode; do
    [ -e "$SUBVOL/boot/$u.img" ] || continue
    cp "$SUBVOL/boot/$u.img" "$MNT/boot/$NAME/"; echo "initrd /$NAME/$u.img"
  done
  echo "initrd /$NAME/initramfs-linux.img"
  extra=$(cat "$SUBVOL/usr/lib/frzr.d/bootconfig.conf" 2>/dev/null || true)
  echo "options root=LABEL=frzr_root rw rootflags=subvol=deployments/$NAME quiet splash loglevel=3 rd.systemd.show_status=auto rd.udev.log_priority=3 $extra"
} > "$MNT/boot/loader/entries/frzr.conf"
echo "default frzr.conf" > "$MNT/boot/loader/loader.conf"
cat "$MNT/boot/loader/entries/frzr.conf"
# Migrationen und Geräte-Anpassungen führt dieses Skript nicht aus. Falls Kazeta welche mitbringt: abbrechen.
if compgen -G "$SUBVOL/usr/lib/frzr.d/*.migration" >/dev/null || [ -e "$SUBVOL/usr/share/device-quirks/id-device" ]; then
  echo "Dieses Kazeta bringt frzr-Migrationen oder device-quirks mit, bitte Skript anpassen"; exit 1
fi
umount "$MNT/boot"; umount "$MNT"

echo ">> 5/6 GCompris-Cartridge"
mount "${L}p3" "$MNT"
"$HERE/build-cart.sh" "$MNT" "$DL"
chown -R root:root "$MNT"
df -h "$MNT" | tail -1
umount "$MNT"

echo ">> 6/6 Dateisysteme prüfen"
fsck.vfat -n "${L}p1"
btrfs check --readonly "${L}p2"
fsck.ext4 -fn "${L}p3"
losetup -d "$L"; L=
ls -lsh "$IMG"
echo ">> Fertig. Komprimieren: xz -T0 -6 -k $IMG"
