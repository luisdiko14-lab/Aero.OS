#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
for file in .github/workflows/build-aero-os-super-lite.yml .github/workflows/test-aero-os-super-lite-vm.yml super-lite/packages.txt super-lite/mkimg.aero-super-lite.sh super-lite/aero-super-lite.apkovl.sh src/aero-shell/main.cpp src/aero-shell/CMakeLists.txt; do
  test -s "$file" || { echo "Missing required Super Lite file: $file" >&2; exit 1; }
done
bash -n super-lite/validate-project.sh super-lite/qemu-smoke-test.sh
sh -n super-lite/mkimg.aero-super-lite.sh super-lite/aero-super-lite.apkovl.sh
ruby -e 'require "yaml"; YAML.load_file(".github/workflows/build-aero-os-super-lite.yml"); YAML.load_file(".github/workflows/test-aero-os-super-lite-vm.yml")'
# Check only the actual Alpine build inputs. Do not scan this validator itself,
# because its rejection-pattern text would otherwise match itself.
if grep -nEi 'apt-get|apt install|apt update|Debian Trixie|debootstrap|live-build' \\
  super-lite/packages.txt super-lite/mkimg.aero-super-lite.sh super-lite/aero-super-lite.apkovl.sh; then
  echo "Super Lite must use Alpine apk/mkimage, not Debian build tooling." >&2
  exit 1
fi
grep -q 'profile_aero_super_lite' super-lite/mkimg.aero-super-lite.sh
grep -q 'AERO_SHELL_BINARY' super-lite/aero-super-lite.apkovl.sh
echo "Aero OS Super Lite source validation passed."
