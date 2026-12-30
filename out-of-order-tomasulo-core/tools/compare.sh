#!/bin/bash
# Size (2-input gates and 2:1 multiplexers) and longest chain of gates for several cores.
# The multiplier is left out (black box): its size does not depend on the configuration.
cd "$(dirname "$0")/.." || exit 1
W=$(mktemp -d); trap 'rm -rf "$W"' EXIT
printf '%-46s %8s %8s %6s\n' configuration gates flops depth
while IFS='|' read -r name par; do
    [ -z "$name" ] && continue
    yosys -q -l "$W/l" -p "read_verilog -Irtl rtl/*.v; blackbox mul_unit; chparam $par ooo_core; hierarchy -top ooo_core; \
        proc; flatten; opt; memory -nomap; memory_map; opt; techmap; opt; dfflegalize -cell \$_DFF_P_ x; abc -g AND,OR,XOR,MUX; opt_clean; \
        tee -o $W/s stat; ltp -noff" > /dev/null 2>&1
    g=$(awk '/_(AND|OR|XOR|MUX|NOT)_/ {s += $NF} END {print s}' "$W/s")
    f=$(awk '/_DFF/ {s += $NF} END {print s}' "$W/s")
    d=$(grep -o 'length=[0-9]*' "$W/l" | tail -1 | cut -d= -f2)
    printf '%-46s %8s %8s %6s\n' "$name" "$g" "$f" "$d"
done <<'C'
default: ROB 16, 4 checkpoints|-set CKPTS 4
no checkpoints, recover at commit|-set CKPTS 0
8 checkpoints|-set CKPTS 8
ROB 8|-set ROB_AW 3
ROB 32|-set ROB_AW 5
load/store queue 4|-set LSQ_AW 2
load/store queue 16|-set LSQ_AW 4
C
