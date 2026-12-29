#!/bin/bash
# Size and logic depth of the arbiters for several N. Depth = longest chain of
# 2-input gates / 2:1 muxes from a register or input to a register or output.
# Usage: make compare
cd "$(dirname "$0")/.." || exit 1
printf '%-20s %4s %8s %6s %7s\n' arbiter N gates FFs depth
for t in prio_lsb rr_arbiter rr_arbiter_rotate wrr_arbiter; do
    for n in 4 8 16 32 64; do
        o=$(yosys -p "read_verilog rtl/*.v; chparam -set N $n $t; synth -flatten -top $t; abc -g AND,OR,XOR,MUX; opt_clean; stat; ltp -noff" 2>&1)
        cells=$(grep "Number of cells" <<<"$o" | tail -1 | awk '{print $4}')
        ff=$(awk '/Printing statistics/{s=0} /_DFF/{s+=$2} END{print s+0}' <<<"$o")
        depth=$(sed -n 's/.*(length=\([0-9]*\)).*/\1/p' <<<"$o" | tail -1)
        printf '%-20s %4d %8d %6d %7d\n' $t $n $((cells - ff)) "$ff" "$depth"
    done
done
