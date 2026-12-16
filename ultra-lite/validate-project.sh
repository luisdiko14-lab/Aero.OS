#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
for file in \
  ultra-lite/external.desc \
  ultra-lite/external.mk \
  ultra-lite/Config.in \
  ultra-lite/aero_ultra_lite_defconfig \
  ultra-lite/package/aero-shell/Config.in \
  ultra-lite/package/aero-shell/aero-shell.mk \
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
bash -n ultra-lite/validate-project.sh super-lite/qemu-smoke-test.sh
ruby -e 'require "yaml"; YAML.load_file(".github/workflows/build-aero-os-ultra-lite.yml")'
grep -q '^name: AERO_ULTRA$' ultra-lite/external.desc
grep -q 'BR2_TOOLCHAIN_BUILDROOT_MUSL=y' ultra-lite/aero_ultra_lite_defconfig
grep -q 'BR2_PACKAGE_QT6=y' ultra-lite/aero_ultra_lite_defconfig
grep -q 'BR2_PACKAGE_AERO_SHELL=y' ultra-lite/aero_ultra_lite_defconfig
grep -q 'AERO_SHELL_SITE_METHOD = local' ultra-lite/package/aero-shell/aero-shell.mk
grep -q 'rootfs.cpio.gz' ultra-lite/boot/grub/grub.cfg
if grep -R -nEi 'alpine:latest|mkimage\.sh|debootstrap|live-build' \
  ultra-lite/aero_ultra_lite_defconfig ultra-lite/Config.in ultra-lite/external.desc \
  ultra-lite/external.mk ultra-lite/package ultra-lite/rootfs-overlay; then
  echo "Ultra Lite must build its own root filesystem, not use a distribution image." >&2
  exit 1
fi
echo "Aero OS Ultra Lite source validation passed."
