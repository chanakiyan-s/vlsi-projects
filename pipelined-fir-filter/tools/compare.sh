#!/bin/bash
# Size and logic depth of low-pass filters with 16, 32 and 64 taps in all four
# architectures. Logic is mapped to 2-input gates and 2:1 muxes. Multipliers are
# counted before mapping, after merging those with identical inputs. depth = longest chain of gates between registers.
# Usage: make compare   (about 1 minute)
cd "$(dirname "$0")/.." || exit 1
names=(direct transposed symmetric serial)
printf '%4s %-11s %11s %7s %6s %6s %s\n' taps core multipliers gates FFs depth "clocks per sample"
for n in 16 32 64; do
    co=$(cd tools && python3 -c "
from gen_coefs import *
print(f'{$n*16}\'h' + ''.join(f'{int(v) & 65535:04X}' for v in quantise(ideal($n), 16)[::-1]))")
    for a in 0 1 2 3; do
        set="read_verilog -sv rtl/*.v; chparam -set ARCH $a -set N $n -set COEFS $co fir_filter"
        m=$(yosys -p "$set; hierarchy -top fir_filter; proc; flatten; opt_clean; opt_merge; opt_clean; stat" 2>&1 | awk '/\$mul /{print $2}')
        # -fast: the full abc script needs many minutes for the direct form
        o=$(yosys -p "$set; synth -flatten -top fir_filter; abc -fast -g AND,OR,XOR,MUX; opt_clean; stat; ltp -noff" 2>&1)
        cells=$(grep "Number of cells" <<<"$o" | tail -1 | awk '{print $4}')
        ff=$(awk '/Printing statistics/{s=0} /_DFF/{s+=$2} END{print s+0}' <<<"$o")
        depth=$(sed -n 's/.*(length=\([0-9]*\)).*/\1/p' <<<"$o" | tail -1)
        printf '%4d %-11s %11d %7d %6d %6d %d\n' $n ${names[$a]} "$m" $((cells - ff)) "$ff" "$depth" "$([ $a = 3 ] && echo $n || echo 1)"
    done
done
