#!/bin/bash
# Size and longest path for different numbers of cores. Usage: make scaling
cd "$(dirname "$0")/.." || exit 1
echo "cores | flip-flops | other cells | gates on the longest path (8 sets, 4 x 32-bit lines, generic Yosys gates)"
for n in 2 4 8; do
    yosys -p "read_verilog rtl/*.v; chparam -set N $n mesi_system; synth -flatten -top mesi_system; ltp -noff; stat" > /tmp/sc.$$ || exit 1
    all=$(grep "Number of cells" /tmp/sc.$$ | tail -1 | awk '{print $4}')
    ff=$(tac /tmp/sc.$$ | sed '/Number of cells/q' | grep DFF | awk '{s+=$2} END {print s}')
    echo "$n | $ff | $((all - ff)) | $(grep -oE 'length=[0-9]+' /tmp/sc.$$ | tail -1 | cut -d= -f2)"
done
rm -f /tmp/sc.$$
