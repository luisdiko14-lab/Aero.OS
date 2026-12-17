#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUTPUT="${1:-$ROOT/dist/Aero-OS-Ultra-Lite-x86_64.iso}"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

TINYCORE_URL="http://www.tinycorelinux.net/17.x/x86_64/release/CorePure64-current.iso"
TINYCORE_ISO="$WORK/CorePure64-current.iso"
ISO_ROOT="$WORK/iso-root"
INITRAMFS_ROOT="$WORK/initramfs-root"

mkdir -p "$ISO_ROOT" "$INITRAMFS_ROOT" "$(dirname "$OUTPUT")"
echo "Downloading CorePure64 from $TINYCORE_URL"
if ! wget --tries=5 --timeout=30 --progress=dot:giga "$TINYCORE_URL" -O "$TINYCORE_ISO"; then
  echo "wget failed; retrying TinyCore ISO with curl" >&2
  curl --fail --location --retry 5 --retry-all-errors --connect-timeout 30 \
    "$TINYCORE_URL" -o "$TINYCORE_ISO"
fi
test -s "$TINYCORE_ISO"
xorriso -osirrox on -indev "$TINYCORE_ISO" -extract / "$ISO_ROOT"
chmod -R u+w "$ISO_ROOT"

for initrd in \
  "$ISO_ROOT/boot/corepure64.gz" \
  "$ISO_ROOT/boot/core.gz" \
  "$ISO_ROOT/cde/corepure64.gz" \
  "$ISO_ROOT/cde/core.gz"; do
  if [[ -s "$initrd" ]]; then
    INITRD="$initrd"
    break
  fi
done
for kernel in \
  "$ISO_ROOT/boot/vmlinuz64" \
  "$ISO_ROOT/boot/vmlinuz"; do
  if [[ -s "$kernel" ]]; then
    KERNEL="$kernel"
    break
  fi
done

if [[ -z "${INITRD:-}" || -z "${KERNEL:-}" ]]; then
  echo "CorePure64 ISO layout was not recognized." >&2
  exit 1
fi

cd "$INITRAMFS_ROOT"
# Device nodes in the source initramfs require privileges unavailable in GitHub Actions.
# Continue with the regular filesystem; devtmpfs can create runtime nodes at boot.
zcat "$INITRD" | cpio -idm --quiet 2>/tmp/aero-cpio-extract.log || true
cp -a "$ROOT/ultra-lite/rootfs-overlay/." "$INITRAMFS_ROOT/"
find . -print0 | cpio --null -o --format=newc --quiet | gzip -9 > "$WORK/aero-corepure64.gz"
chmod u+w "$INITRD"
cp "$WORK/aero-corepure64.gz" "$INITRD"
cp "$ROOT/ultra-lite/boot/grub/grub.cfg" "$ISO_ROOT/boot/grub/grub.cfg"

grub-mkrescue -o "$OUTPUT" "$ISO_ROOT"
test -s "$OUTPUT"
echo "Created TinyCore Ultra Lite ISO: $OUTPUT"
