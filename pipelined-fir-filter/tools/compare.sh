#!/bin/bash
# Size and logic depth of the default 32-tap filter in all architectures. All
# logic is mapped to 2-input gates and 2:1 muxes. Multipliers are counted before
# mapping. depth = longest chain of gates between registers. Usage: make compare
cd "$(dirname "$0")/.." || exit 1
names=(direct transposed symmetric serial); rate=(1 1 1 32); lat=(2 4 8 36)
printf '%-11s %11s %7s %6s %6s %8s %s\n' core multipliers gates FFs depth latency "clocks per sample"
for a in 0 1 2 3; do
    m=$(yosys -p "read_verilog -sv rtl/*.v; chparam -set ARCH $a fir_filter; hierarchy -top fir_filter; proc; flatten; opt_clean; stat" 2>&1 | awk '/\$mul /{print $2}')
    o=$(yosys -p "read_verilog -sv rtl/*.v; chparam -set ARCH $a fir_filter; synth -flatten -top fir_filter; abc -g AND,OR,XOR,MUX; opt_clean; stat; ltp -noff" 2>&1)
    cells=$(grep "Number of cells" <<<"$o" | tail -1 | awk '{print $4}')
    ff=$(awk '/Printing statistics/{s=0} /_DFF/{s+=$2} END{print s+0}' <<<"$o")
    depth=$(sed -n 's/.*(length=\([0-9]*\)).*/\1/p' <<<"$o" | tail -1)
    printf '%-11s %11d %7d %6d %6d %8d %d\n' ${names[$a]} "$m" $((cells - ff)) "$ff" "$depth" "${lat[$a]}" "${rate[$a]}"
done
