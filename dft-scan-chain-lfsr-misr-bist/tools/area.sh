#!/bin/bash
# What test costs: cells before scan, after scan, and with the BIST hardware.
cd "$(dirname "$0")/.."
CORE="rtl/scan_dff.v rtl/scan_wrap_in.v netlist/core_scan.v"
cells() { # files, top
    yosys -p "read_verilog -Irtl $1; synth -flatten -top $2; abc -g AND,OR,NAND,NOR,XOR,XNOR,MUX; opt_clean; tee -o /dev/stdout stat" 2>/dev/null |
      awk '/Number of cells/ {c=$4} /DFF/ {f+=$2; g=1} /Number of cells/ {f=0} END {printf "%d %d\n", c-f, f}'
}
printf '%-44s %8s %12s\n' "" "gates" "flip-flops"
a=($(cells rtl/core.v core));                 printf '%-44s %8d %12d\n' "core.v without test logic" ${a[@]}
b=($(cells "$CORE" core_scan));               printf '%-44s %8d %12d\n' "with scan, wrapper cells and test point" ${b[@]}
c=($(cells "rtl/lbist_top.v rtl/bist_ctrl.v rtl/lfsr.v rtl/misr.v rtl/phase_shifter.v $CORE" lbist_top))
printf '%-44s %8d %12d\n' "with logic BIST" ${c[@]}
echo "scan adds $((b[0]-a[0])) gates and $((b[1]-a[1])) flip-flops, BIST adds $((c[0]-b[0])) gates and $((c[1]-b[1])) flip-flops"
