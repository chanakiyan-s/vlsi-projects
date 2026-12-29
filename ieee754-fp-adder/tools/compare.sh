#!/bin/bash
# Size and logic depth, mapped to 2-input gates and 2:1 muxes. depth = longest chain
# of gates between registers. The same RTL is mapped three times:
#   small     the default ABC script, saves gates and turns fast adders into slow ones
#   balanced  keeps the structure that Yosys gave the adders
#   fast      restructures everything for depth
# Usage: make compare   (about 1 minute)
cd "$(dirname "$0")/.." || exit 1
G="-g AND,OR,XOR,MUX"
printf '%-9s %-7s %-9s %6s %6s %6s\n' format core effort gates FFs depth
for f in "float16 5 10" "bfloat16 8 7" "float32 8 23" "float64 11 52"; do
    read -r name ew fw <<<"$f"
    for d in 0 1; do for s in small balanced fast; do
        case $s in
            small)    m="synth -flatten -top fp_adder; abc $G";;
            balanced) m="synth -noabc -flatten -top fp_adder; abc $G -script +strash;dch;map";;
            fast)     m="synth -noabc -flatten -top fp_adder; abc $G -script +strash;if,-g;strash;if,-g;strash;dch;map";;
        esac
        # each command is its own -p, because the scripts contain semicolons
        o=$(yosys -p "read_verilog -sv rtl/*.v; chparam -set DUAL $d -set EW $ew -set FW $fw fp_adder" \
                  -p "${m%%; abc*}" -p "abc ${m##*; abc }" -p "opt_clean; stat; ltp -noff" 2>&1)
        cells=$(grep "Number of cells" <<<"$o" | tail -1 | awk '{print $4}')
        ff=$(awk '/Printing statistics/{s=0} /_DFF/{s+=$2} END{print s+0}' <<<"$o")
        depth=$(sed -n 's/.*(length=\([0-9]*\)).*/\1/p' <<<"$o" | tail -1)
        printf '%-9s %-7s %-9s %6d %6d %6d\n' "$name" "$([ $d = 1 ] && echo dual || echo single)" $s $((cells - ff)) "$ff" "$depth"
    done; done
done
