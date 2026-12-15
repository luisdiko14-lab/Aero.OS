#!/usr/bin/env bash
set -euo pipefail
ISO="${1:?Usage: qemu-smoke-test.sh path/to.iso}"
test -s "$ISO"
command -v qemu-system-x86_64 >/dev/null
LOG="$(mktemp)"
PID=""
cleanup() {
  if [[ -n "$PID" ]]; then kill "$PID" 2>/dev/null || true; wait "$PID" 2>/dev/null || true; fi
  rm -f "$LOG"
}
trap cleanup EXIT
qemu-system-x86_64 \
  -machine accel=tcg \
  -cpu max \
  -m 2048 \
  -smp 2 \
  -boot order=d \
  -cdrom "$ISO" \
  -display none \
  -serial "file:$LOG" \
  -monitor none \
  -no-reboot \
  -no-shutdown &
PID=$!
sleep 35
if ! kill -0 "$PID" 2>/dev/null; then
  cat "$LOG" || true
  echo "QEMU exited before the smoke-test window ended."
  exit 1
fi
kill "$PID"
wait "$PID" 2>/dev/null || true
PID=""
if grep -Eqi 'could not load|failed to open|No bootable device|Boot failed' "$LOG"; then
  cat "$LOG"
  echo "QEMU reported a boot or media error."
  exit 1
fi
echo "QEMU remained running for 35 seconds with the ISO attached."
echo "Note: this is a boot-process smoke test, not proof of a successful graphical login."
