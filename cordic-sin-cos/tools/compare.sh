#!/bin/bash
# Size and logic depth. Everything is mapped to 2-input gates and 2:1 muxes.
# depth = longest chain of them between registers or ports. Usage: make compare
cd "$(dirname "$0")/.." || exit 1
printf '%-10s %-22s %7s %6s %6s %s\n' core "W PW N G" gates FFs depth "clocks per result"
for c in "16 16 16 6" "12 12 12 5" "24 24 24 7"; do for p in 1 0; do
    set -- $c
    o=$(yosys -p "read_verilog rtl/*.v; chparam -set PIPELINED $p -set W $1 -set PW $2 -set N $3 -set G $4 cordic_sincos; synth -flatten -top cordic_sincos; abc -g AND,OR,XOR,MUX; opt_clean; stat; ltp -noff" 2>&1)
    cells=$(grep "Number of cells" <<<"$o" | tail -1 | awk '{print $4}')
    ff=$(awk '/Printing statistics/{s=0} /_DFF/{s+=$2} END{print s+0}' <<<"$o")
    depth=$(sed -n 's/.*(length=\([0-9]*\)).*/\1/p' <<<"$o" | tail -1)
    printf '%-10s %-22s %7d %6d %6d %d\n' "$([ $p = 1 ] && echo pipelined || echo iterative)" "$c" $((cells - ff)) "$ff" "$depth" "$([ $p = 1 ] && echo 1 || echo $(($3 + 1)))"
done; done
