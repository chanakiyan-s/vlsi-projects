#!/bin/bash
# Size and longest path of the core alone, after generic synthesis. Usage: make paths
cd "$(dirname "$0")/.." || exit 1
W=$(mktemp -d); trap 'rm -rf "$W"' EXIT
yosys -p "read_verilog -Irtl/core rtl/core/*.v; synth -flatten -top rv32_core; abc -g AND,OR,XOR,MUX; opt_clean; tee -o $W/s stat; tee -o $W/l ltp -noff" > /dev/null 2>&1
echo "core: $(grep -m1 'Number of cells' "$W/s" | awk '{print $4}') cells, $(grep _DFF "$W/s" | awk '{s+=$2} END {print s}') flip-flops, longest path $(grep -oE 'length=[0-9]+' "$W/l" | cut -d= -f2) gates"
echo "the path goes through:"
grep -oE '\\[A-Za-z_.0-9]+( \[[0-9]+\])?' "$W/l" | sed 's/^.//; s/ \[.*//' | grep -v "^rv32_core" | awk '$0 != p {printf "%s%s", (NR > 1 ? " > " : "  "), $0; p = $0} END {print ""}' 
echo "size of each block, synthesised alone (cells / flip-flops):"
for t in rv32_core "ahb_ram -set WORDS 4096" ahb_fabric "ahb_apb_bridge -set NSLV 5 -set SLV_AW 28 -set POSTED 0" apb_uart apb_timer_gpio "plic -set NSRC 3 -set NCTX 1 -set PIPE 0 -set EDGE_SRC 8"; do
    set -- $t; top=$1; shift; par=""; [ $# -gt 0 ] && par="chparam $* $top;"
    yosys -p "read_verilog -Irtl/core rtl/*.v rtl/core/*.v rtl/bus/*.v rtl/periph/*.v; blackbox sram_2p; $par synth -flatten -top $top; tee -o $W/$top stat" > /dev/null 2>&1
    printf '  %-16s %6d / %d\n' "$top" "$(grep -m1 'Number of cells' "$W/$top" | awk '{print $4}')" "$(grep _DFF "$W/$top" | awk '{s+=$2} END {print s}')"
done
