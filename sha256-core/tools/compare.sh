#!/bin/bash
# Size, logic depth and speed of all twelve configurations, mapped to 2-input
# gates and 2:1 muxes in two ways:
#   small = the default Yosys/ABC script. It saves area and turns every adder
#           into a ripple-carry chain
#   fast  = structure kept, so adders stay parallel-prefix (Brent-Kung) adders
# depth = longest chain of gates between registers or ports.
# speed = 512 bits / (clocks per block x fast depth), relative to the first row.
# An estimate for comparing rows, not a timing report.
cd "$(dirname "$0")/.." || exit 1
map() {   # UNROLL PRECOMP CSA abc-options -> gates FFs depth
    o=$(yosys -p "read_verilog rtl/*.v; chparam -set UNROLL $1 -set PRECOMP $2 -set CSA $3 sha256_top; synth -flatten -top sha256_top -run begin:fine; opt -fast -full; memory_map; opt -undriven -fine; techmap; opt -fast; abc -g AND,OR,XOR,MUX $4; opt_clean; stat; ltp -noff" 2>&1)
    cells=$(grep "Number of cells" <<<"$o" | tail -1 | awk '{print $4}')
    ff=$(awk '/Printing statistics/{s=0} /_DFF|_SDFF/{s+=$2} END{print s+0}' <<<"$o")
    depth=$(sed -n 's/.*(length=\([0-9]*\)).*/\1/p' <<<"$o" | tail -1)
    echo "$((cells - ff)) $ff $depth"
}
one() {
    read -r g1 f1 d1 <<<"$(map $1 $2 $3 "")"
    read -r g2 f2 d2 <<<"$(map $1 $2 $3 "-script +strash;dch;map")"
    echo "$1 $2 $3 $f2 $g1 $d1 $g2 $d2 $((64 / $1 + 1))"
}
export -f map one
printf '%-6s %-7s %-3s %5s | %6s %5s | %6s %5s | %12s %6s %12s\n' UNROLL PRECOMP CSA FFs small depth fast depth clocks/block speed speed/gates
for u in 1 2 4; do for p in 0 1; do for c in 0 1; do echo $u $p $c; done; done; done |
    xargs -P 4 -L 1 bash -c 'one $0 $1 $2' | sort -n |
    awk '{sp = 1 / ($8 * $9); if (NR == 1) {s0 = sp; g0 = $7}
          printf "%-6s %-7s %-3s %5d | %6d %5d | %6d %5d | %12d %6.2f %12.2f\n", $1, $2, $3, $4, $5, $6, $7, $8, $9, sp/s0, (sp/s0)/($7/g0)}'
