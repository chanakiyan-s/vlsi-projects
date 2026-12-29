#!/bin/bash
# Size and logic depth of the configurations, mapped to 2-input gates. An XOR counts as one
# gate, so the numbers show trends, not real area or timing. depth = longest chain of gates
# between registers, inputs and outputs. "clocks" = request to answer.
# Usage: make compare
cd "$(dirname "$0")/.." || exit 1
X=${X:-32}
one() {  # top, parameters
    yosys -p "read_verilog rtl/*.v; chparam $2 $1; synth -noabc -flatten -top $1" \
          -p "abc -g AND,OR,XOR -script +strash;map; opt_clean; stat; ltp -noff" 2>&1 |
    awk '/Number of cells/{c=$4; f=0}   # stat is printed twice, keep the last
          /_DFF|_SDFF/{f+=$2} /length=/{match($0,/length=[0-9]+/); d=substr($0,RSTART+7,RLENGTH-7)} END{printf "%7d %7d %7d", c-f, f, d}'
}
printf '%-46s %7s %7s %7s  %s\n' "XLEN = $X" gates FF depth clocks
printf '%-46s %s  %s\n' "mul_serial, radix-2"        "$(one mul_serial "-set XLEN $X -set BOOTH 0")" $((X + 2))
printf '%-46s %s  %s\n' "mul_serial, radix-4 Booth"  "$(one mul_serial "-set XLEN $X -set BOOTH 1")" $((X/2 + 3))
printf '%-46s %s  %s\n' "mul_fast"                   "$(one mul_fast "-set XLEN $X")" 2
i=0
for a in "restoring" "non-restoring" "radix-4"; do for s in 0 1; do
    case $i in 0) c=$((X + 3));; 1) c=$((X + 4));; 2) c=$((X/2 + 4));; esac
    [ $s = 1 ] && case $i in 0) c="4 to $((X + 4))";; 1) c="4 to $((X + 5))";; 2) c="4 to $((X/2 + 4))";; esac
    printf '%-46s %s  %s\n' "div_core, $a$([ $s = 1 ] && echo ', skip')" "$(one div_core "-set XLEN $X -set ARCH $i -set SKIP $s")" "$c"
done; i=$((i + 1)); done
for p in "0 0 0 0" "0 0 0 1" "1 0 1 0" "1 0 1 1" "2 2 1 1"; do set -- $p
    printf '%-46s %s\n' "muldiv_unit MUL=$1 DIV=$2 SKIP=$3 FUSE=$4" \
        "$(one muldiv_unit "-set XLEN $X -set MUL_ARCH $1 -set DIV_ARCH $2 -set SKIP $3 -set FUSE $4")"
done
