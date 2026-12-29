#!/bin/bash
# Compares the two latency settings after generic synthesis. Usage: make paths
cd "$(dirname "$0")/.." || exit 1
W=$(mktemp -d); trap 'rm -rf "$W"' EXIT
for ll in 0 1; do
    yosys -p "read_verilog rtl/*.v; chparam -set LOW_LATENCY $ll ahb_apb_bridge; synth -flatten -top ahb_apb_bridge; abc -g AND,OR,XOR,MUX; opt_clean; tee -o $W/stat stat; tee -o $W/ltp ltp -noff" > "$W/log" 2>&1
    yosys -p "read_verilog rtl/*.v; chparam -set LOW_LATENCY $ll ahb_apb_bridge; synth -flatten -top ahb_apb_bridge; splitnets -ports; opt_clean; \
        tee -o $W/hro select -list o:hreadyout %ci*:-\$_DFF_PN0_,\$_DFF_PN1_,\$_DFFE_PN0P_,\$_DFFE_PN0N_,\$_DFFE_PN1P_ i:* %i; \
        tee -o $W/all select -list o:* %ci*:-\$_DFF_PN0_,\$_DFF_PN1_,\$_DFFE_PN0P_,\$_DFFE_PN0N_,\$_DFFE_PN1P_ i:* %i" > "$W/log2" 2>&1
    echo "LOW_LATENCY=$ll: $(grep -m1 'Number of cells' "$W/stat" | awk '{print $4}') cells, $(grep -E '_DFF' "$W/stat" | awk '{s+=$2} END {print s}') flip-flops, longest path $(grep -oE 'length=[0-9]+' "$W/ltp" | cut -d= -f2) gates"
    pins() { grep -oE '/[a-z]+' "$1" | tr -d / | sort -u | tr '\n' ' '; }
    a=$(pins "$W/all"); echo "    inputs with a direct path to any output: ${a:-none}"
    a=$(pins "$W/hro"); echo "    inputs with a direct path to HREADYOUT:  ${a:-none}"
done
