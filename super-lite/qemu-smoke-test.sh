#!/usr/bin/env bash
set -euo pipefail
ISO="${1:?Usage: qemu-smoke-test.sh path/to.iso}"
test -s "$ISO"
command -v qemu-system-x86_64 >/dev/null
run_test() {
  local label="$1"; shift
  local log pid
  log="$(mktemp)"
  qemu-system-x86_64 "$@" -machine accel=tcg -cpu max -m 2048 -smp 2 -boot order=d -cdrom "$ISO" -display none -serial "file:$log" -monitor none -no-reboot -no-shutdown &
  pid=$!
  sleep 35
  if ! kill -0 "$pid" 2>/dev/null; then cat "$log" || true; rm -f "$log"; echo "$label boot process exited early." >&2; return 1; fi
  kill "$pid"; wait "$pid" 2>/dev/null || true
  if grep -Eqi 'No bootable device|Boot failed|could not load|failed to open' "$log"; then cat "$log"; rm -f "$log"; return 1; fi
  rm -f "$log"
  echo "$label QEMU smoke test passed (35-second process check)."
}
run_test BIOS

OVMF_CODE=""
for candidate in \
  /usr/share/OVMF/OVMF_CODE_4M.fd \
  /usr/share/OVMF/OVMF_CODE.fd \
  /usr/share/OVMF/OVMF_CODE_4M.ms.fd \
  /usr/share/OVMF/OVMF_CODE.ms.fd; do
  if test -r "$candidate"; then
    OVMF_CODE="$candidate"
    break
  fi
done
if test -z "$OVMF_CODE"; then
  OVMF_CODE="$(find /usr/share/OVMF -maxdepth 1 -type f -name 'OVMF_CODE*.fd' ! -name '*secboot*' ! -name '*vars*' -print -quit)"
fi
if test -n "$OVMF_CODE"; then
  if test -r "$OVMF_CODE"; then
    run_test UEFI -bios "$OVMF_CODE"
  else
    echo "UEFI firmware was found but is not readable: $OVMF_CODE" >&2
  fi
else
  echo "UEFI firmware not available; BIOS smoke test remains complete."
fi

echo "QEMU smoke tests complete; this does not validate visual desktop login."
