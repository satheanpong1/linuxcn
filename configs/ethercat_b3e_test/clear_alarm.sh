#!/bin/bash
# Clear AL.180 / CiA-402 faults on all Delta B3E drives (p2..p8) and leave them in "Shutdown"

set -euo pipefail

DRIVES=(2 3 4 5 6 7 8)

if ! command -v sg >/dev/null; then
    echo "sg command not found (install sg / sudo-graphite or adjust script)" >&2
    exit 1
fi

echo "===> Clearing faults on drives: ${DRIVES[*]}"
for p in "${DRIVES[@]}"; do
  echo "-- drive p${p}"
  sg ethercat -c "ethercat state -p${p} PREOP" || true
  sg ethercat -c "ethercat download -p${p} -t uint16 0x6040 0 0x0080" || true
  sleep 0.2
  sg ethercat -c "ethercat download -p${p} -t uint8 0x60C2 1 1" || true
  sg ethercat -c "ethercat download -p${p} -t uint8 0x60C2 2 0" || true
  sg ethercat -c "ethercat download -p${p} -t int8  0x6060 0 8" || true
  sg ethercat -c "ethercat download -p${p} -t int32 0x6093 1 5" || true
  sg ethercat -c "ethercat download -p${p} -t int32 0x6093 2 16777216" || true
  sleep 0.2
  sg ethercat -c "ethercat download -p${p} -t uint16 0x6040 0 0x0006" || true
  sleep 0.2
done

echo "===> Requesting OP state"
sg ethercat -c "ethercat state OP" || true
sg ethercat -c "ethercat slaves"
