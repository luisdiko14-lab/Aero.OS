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
# Split 4M firmware must be attached as pflash; -bios cannot load it.
OVMF_VARS="$(mktemp)"
cp /usr/share/OVMF/OVMF_VARS_4M.fd "$OVMF_VARS"
run_test UEFI -drive if=pflash,format=raw,readonly=on,file=/usr/share/OVMF/OVMF_CODE_4M.fd -drive "if=pflash,format=raw,file=$OVMF_VARS"
rm -f "$OVMF_VARS"
echo "BIOS and UEFI smoke tests passed; this does not validate visual desktop login."
