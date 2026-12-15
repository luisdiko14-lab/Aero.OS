#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

required=(
  config/package-lists/aero.list.chroot
  config/hooks/live/0100-build-aero.hook.chroot
  config/includes.chroot/usr/src/aero-shell/main.cpp
  config/includes.chroot/usr/src/aero-shell/CMakeLists.txt
  config/includes.chroot/usr/local/bin/aero-effects
  config/includes.chroot/usr/local/bin/aero-update
  config/includes.chroot/usr/local/bin/aero-recovery
  config/includes.chroot/usr/local/bin/aero-install
  config/includes.chroot/usr/local/bin/aero-install-debian
  config/includes.chroot/usr/local/bin/aero-effects-settings
  config/includes.chroot/usr/local/bin/aero-install-terminal
  config/includes.chroot/etc/lightdm/lightdm.conf.d/20-aero.conf
)
for file in "${required[@]}"; do
  test -s "$file" || { echo "Required Aero component missing: $file" >&2; exit 1; }
done

ruby -e 'require "yaml"; YAML.load_file(".github/workflows/build-aero-os-lite.yml")'
bash -n scripts/*.sh
while IFS= read -r -d '' file; do
  sh -n "$file"
done < <(find config/includes.chroot/usr/local/bin -type f -print0)

cmp -s src/aero-shell/main.cpp config/includes.chroot/usr/src/aero-shell/main.cpp || {
  echo "Desktop source and live-image source differ." >&2
  exit 1
}
duplicates="$(awk '!/^[[:space:]]*#/ && NF { print $1 }' config/package-lists/aero.list.chroot | sort | uniq -d)"
if [ -n "$duplicates" ]; then
  echo "Duplicate packages found in Aero package list: $duplicates" >&2
  exit 1
fi

grep -q 'username=aero' .github/workflows/build-aero-os-lite.yml
grep -q 'calamares' config/package-lists/aero.list.chroot
grep -q 'debian-installer-launcher' config/package-lists/aero.list.chroot
grep -q 'timeshift' config/package-lists/aero.list.chroot
grep -q 'picom' config/package-lists/aero.list.chroot
grep -q 'zenity' config/package-lists/aero.list.chroot
grep -q 'lxpolkit' config/package-lists/aero.list.chroot
if grep -RniE 'ubuntu-(desktop|minimal)|ubuntu-base' config src; then
  echo "Aero OS Lite must remain Debian-based, not Ubuntu-based." >&2
  exit 1
fi

echo "Aero OS Lite source validation passed."
