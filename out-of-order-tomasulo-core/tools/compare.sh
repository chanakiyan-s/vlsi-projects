#!/bin/bash
# Size (2-input gates and 2:1 multiplexers) and longest chain of gates for several cores.
# Adders are mapped to the simplest form (ripple carry), so the depth is pessimistic.
# A 16-entry load/store queue is not in the list: Yosys 0.33 did not finish it in 28 minutes.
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
C
echo; echo "longest chain of gates inside single blocks, default sizes"
for m in reservation_station alu load_store_queue rename_table reorder_buffer; do
    c=""; [ $m = reservation_station ] && c="chparam -set PW 74 $m;"
    yosys -q -l "$W/l" -p "read_verilog -Irtl rtl/$m.v; $c hierarchy -top $m; proc; flatten; opt; memory -nomap; memory_map; \
        opt; techmap; opt; dfflegalize -cell \$_DFF_P_ x; abc -g AND,OR,XOR,MUX; opt_clean; ltp -noff" > /dev/null 2>&1
    printf '%-46s %24s\n' "$m" "$(grep -o 'length=[0-9]*' "$W/l" | tail -1 | cut -d= -f2)"
done
