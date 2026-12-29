#!/bin/bash
# Size and logic depth of both S-boxes and of all four configurations.
# Everything is mapped to 2-input gates and 2:1 muxes. depth = longest chain of
# them between registers or ports. Usage: make compare
cd "$(dirname "$0")/.." || exit 1
printf '%-16s %-10s %-8s %7s %6s %6s\n' module S-box decrypt gates FFs depth
run() {   # top | COMPOSITE | DECRYPT ("" = no such parameter)
    p="-set COMPOSITE $2"; [ -n "$3" ] && p="$p -set DECRYPT $3"
    o=$(yosys -p "read_verilog rtl/*.v; chparam $p $1; synth -flatten -top $1; abc -g AND,OR,XOR,MUX; opt_clean; stat; ltp -noff" 2>&1)
    cells=$(grep "Number of cells" <<<"$o" | tail -1 | awk '{print $4}')
    ff=$(awk '/Printing statistics/{s=0} /_DFF/{s+=$2} END{print s+0}' <<<"$o")
    depth=$(sed -n 's/.*(length=\([0-9]*\)).*/\1/p' <<<"$o" | tail -1)
    printf '%-16s %-10s %-8s %7d %6d %6d\n' "$1" "$([ "$2" = 1 ] && echo composite || echo table)" "${3:--}" $((cells - ff)) "$ff" "$depth"
}
for c in 0 1; do run aes_sbox $c ""; done
for t in aes128_core aes128_modes; do for d in 1 0; do for c in 0 1; do run $t $c $d; done; done; done
