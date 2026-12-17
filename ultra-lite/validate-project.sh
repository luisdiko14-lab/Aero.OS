#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
for file in \
  ultra-lite/build-tinycore.sh \
  ultra-lite/rootfs-overlay/etc/inittab \
  ultra-lite/rootfs-overlay/usr/sbin/aero-session \
  ultra-lite/rootfs-overlay/usr/bin/qterminal \
  ultra-lite/boot/grub/grub.cfg \
  .github/workflows/build-aero-os-ultra-lite.yml \
  super-lite/qemu-smoke-test.sh \
  src/aero-shell/main.cpp \
  src/aero-shell/CMakeLists.txt; do
  test -s "$file" || { echo "Missing required Ultra Lite file: $file" >&2; exit 1; }
done
sh -n ultra-lite/rootfs-overlay/usr/sbin/aero-session ultra-lite/rootfs-overlay/usr/bin/qterminal
bash -n ultra-lite/build-tinycore.sh ultra-lite/validate-project.sh super-lite/qemu-smoke-test.sh
ruby -e 'require "yaml"; YAML.load_file(".github/workflows/build-aero-os-ultra-lite.yml")'
grep -q 'CorePure64' ultra-lite/build-tinycore.sh
grep -q 'tinycorelinux.net/17.x/x86_64/release/CorePure64-current.iso' ultra-lite/build-tinycore.sh
grep -q 'Aero OS Ultra Lite' ultra-lite/boot/grub/grub.cfg
grep -q 'vmlinuz64' ultra-lite/build-tinycore.sh
grep -q 'corepure64.gz' ultra-lite/build-tinycore.sh
if grep -R -nEi 'Buildroot-built|BR2_|buildroot\.git|BR2_EXTERNAL' \
  ultra-lite --exclude='validate-project.sh'; then
  echo "Ultra Lite must use TinyCore as its distribution base; Buildroot is not allowed." >&2
  exit 1
fi
echo "Aero OS Ultra Lite source validation passed."
