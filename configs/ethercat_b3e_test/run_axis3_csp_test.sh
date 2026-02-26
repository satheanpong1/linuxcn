#!/bin/bash
# Bring up EtherCAT and start a halrun session that enables B3E_1 (station #3)
# Usage: ./run_axis3_csp_test.sh [target_counts] [netif]

set -euo pipefail

TARGET_COUNTS=${1:-16777216}
NETIF=${2:-enp1s0}
MASTER_INDEX=2
EXPECTED_SLAVES=8

echo "===> Bringing EtherCAT bus to OP"
sudo -v
bash ~/ethercat_bringup_op.sh "${NETIF}" "${MASTER_INDEX}" "${EXPECTED_SLAVES}"

echo "===> Launching halrun with CSP test setup (target ${TARGET_COUNTS} counts)"
HAL_SCRIPT=$(mktemp --suffix=.hal)
trap 'rm -f "${HAL_SCRIPT}"' EXIT

cat > "${HAL_SCRIPT}" <<EOF
loadrt threads name1=servo-thread period1=1000000
loadusr -W lcec_conf /home/clara/ethercat-mixed.xml
loadrt lcec

addf lcec.read-all      servo-thread
addf lcec.write-all     servo-thread

setp lcec.0.B3E_0.mode-of-operation 8
setp lcec.0.B3E_1.mode-of-operation 8

start

# Enable station #3 (B3E_1) and command the requested target
setp lcec.0.B3E_1.cia-controlword 0
setp lcec.0.B3E_1.cia-controlword 6
setp lcec.0.B3E_1.cia-controlword 7
setp lcec.0.B3E_1.cia-controlword 15
setp lcec.0.B3E_1.target-position ${TARGET_COUNTS}

show pin lcec.0.B3E_1.actual-position
EOF

echo "===> halrun is now interactive; type 'exit' when finished"
halrun -I -f "${HAL_SCRIPT}"
