#!/bin/bash
# Size and logic depth of the controller for several numbers of sources and pipeline
# settings, after generic synthesis. Usage: make paths
cd "$(dirname "$0")/.." || exit 1
W=$(mktemp -d); trap 'rm -rf "$W"' EXIT
one() {
    yosys -p "read_verilog rtl/*.v; chparam -set NSRC $1 -set PIPE $2 plic; synth -flatten -top plic; abc -g AND,OR,XOR,MUX; opt_clean; tee -o $W/$1.$2.s stat; tee -o $W/$1.$2.l ltp -noff" > /dev/null 2>&1
    echo "NSRC=$1 PIPE=$2: $(grep -m1 'Number of cells' "$W/$1.$2.s" | awk '{print $4}') cells, $(grep -E '_DFF' "$W/$1.$2.s" | awk '{s+=$2} END {print s}') flip-flops, longest path $(grep -oE 'length=[0-9]+' "$W/$1.$2.l" | cut -d= -f2) gates"
}
for n in 7 31 127; do for p in 0 1 2; do one $n $p; done; done
