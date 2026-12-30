#!/bin/bash
# Size and longest path of the core alone, after generic synthesis. Usage: make paths
cd "$(dirname "$0")/.." || exit 1
W=$(mktemp -d); trap 'rm -rf "$W"' EXIT
yosys -p "read_verilog -Irtl/core rtl/core/*.v; synth -flatten -top rv32_core; abc -g AND,OR,XOR,MUX; opt_clean; tee -o $W/s stat; tee -o $W/l ltp -noff" > /dev/null 2>&1
echo "core: $(grep -m1 'Number of cells' "$W/s" | awk '{print $4}') cells, $(grep _DFF "$W/s" | awk '{s+=$2} END {print s}') flip-flops, longest path $(grep -oE 'length=[0-9]+' "$W/l" | cut -d= -f2) gates"
echo "the path goes through:"
grep -oE '\\[A-Za-z_.0-9]+( \[[0-9]+\])?' "$W/l" | sed 's/^.//; s/ \[.*//' | grep -v "^rv32_core" | awk '$0 != p {printf "%s%s", (NR > 1 ? " > " : "  "), $0; p = $0} END {print ""}' 
