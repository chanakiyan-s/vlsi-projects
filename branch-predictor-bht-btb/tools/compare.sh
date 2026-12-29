#!/bin/bash
# Size and logic depth, mapped to 2-input gates and 2:1 muxes. depth = longest chain of
# gates between registers or ports. All tables are built from flip-flops here; large ones
# would be RAM macros on a chip. Usage: make compare
cd "$(dirname "$0")/.." || exit 1
printf '%-44s %7s %6s %6s\n' configuration gates FFs depth
row() {   # name | parameters
    local o cells ff depth
    o=$(yosys -p "read_verilog -sv -Irtl rtl/*.v; chparam $2 branch_predictor; synth -flatten -top branch_predictor" \
              -p "abc -g AND,OR,XOR,MUX" -p "opt_clean; stat; ltp -noff" 2>&1)
    cells=$(grep "Number of cells" <<<"$o" | tail -1 | awk '{print $4}')
    ff=$(awk '/Printing statistics/{s=0} /_DFF/{s+=$2} END{print s+0}' <<<"$o")
    depth=$(sed -n 's/.*(length=\([0-9]*\)).*/\1/p' <<<"$o" | tail -1)
    printf '%-44s %7d %6d %6d\n' "$1" $((cells - ff)) "$ff" "$depth"
}
row "bimodal"                                     "-set PRED 0"
row "gshare"                                      "-set PRED 1"
row "tournament (default)"                        "-set PRED 2"
row "tournament, BTB tag 8 bits instead of 26"    "-set PRED 2 -set BTB_TAG_W 8"
row "tournament, BTB 8 sets x 4 ways"             "-set PRED 2 -set BTB_SET_AW 3 -set BTB_WAYS 4"
row "tournament, BTB 32 sets x 1 way"             "-set PRED 2 -set BTB_SET_AW 5 -set BTB_WAYS 1"
