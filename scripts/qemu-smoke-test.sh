#!/usr/bin/env bash
set -euo pipefail
ISO="${1:?Usage: qemu-smoke-test.sh path/to.iso}"
test -s "$ISO"
command -v qemu-system-x86_64 >/dev/null
run_smoke() {
  local label="$1"
  shift
  local log pid
  log="$(mktemp)"
  qemu-system-x86_64 "$@" \
    -machine accel=tcg \
    -cpu max \
    -m 2048 \
    -smp 2 \
    -boot order=d \
    -cdrom "$ISO" \
    -display none \
    -serial "file:$log" \
    -monitor none \
    -no-reboot \
    -no-shutdown &
  pid=$!
  sleep 35
  if ! kill -0 "$pid" 2>/dev/null; then
    cat "$log" || true
    rm -f "$log"
    echo "$label QEMU process exited before the smoke-test window ended."
    return 1
  fi
  kill "$pid"
  wait "$pid" 2>/dev/null || true
  if grep -Eqi 'could not load|failed to open|No bootable device|Boot failed' "$log"; then
    cat "$log"
    rm -f "$log"
    echo "$label QEMU reported a boot or media error."
    return 1
  fi
  rm -f "$log"
  echo "$label QEMU smoke test passed (35-second boot-process window)."
}
# Legacy BIOS boot path.
run_smoke "BIOS"
# UEFI boot path using the OVMF firmware installed by the workflow.
# Split 4M firmware must be attached as pflash; -bios cannot load it.
OVMF_VARS="$(mktemp)"
cp /usr/share/OVMF/OVMF_VARS_4M.fd "$OVMF_VARS"
run_smoke "UEFI" -drive if=pflash,format=raw,readonly=on,file=/usr/share/OVMF/OVMF_CODE_4M.fd -drive "if=pflash,format=raw,file=$OVMF_VARS"
rm -f "$OVMF_VARS"
echo "Both firmware smoke tests passed. This is not a substitute for visual login or installer testing."
