#!/bin/bash
# How long do plain random numbers need to find ONE wrong wire in a 64-bit Kogge-Stone adder?
# The wire into the cell of bit 63 is moved by one column, in a different level each time.
# Compare with a systematic set of carry chains. Usage: make hunt   (N = number of additions)
cd "$(dirname "$0")/.." || exit 1
N=${N:-1000000000}
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
echo "64-bit Kogge-Stone, one wrong wire at bit 63. A wrong wire in level l joins with column 63 - 2^l - 1."
for l in 0 1 2 3 4 5; do
    rm -rf "$T/rtl"; cp -r rtl "$T/rtl"
    sed -i "s/4: if (i >= s) src = i - s;/4: if (i >= s) src = (l == $l \&\& i == W-1) ? i - s - 1 : i - s;/" "$T/rtl/prefix_net.v"
    cmp -s rtl/prefix_net.v "$T/rtl/prefix_net.v" && { echo "pattern not found"; exit 1; }
    verilator --cc --exe --build -O3 -CFLAGS "-O2 -DARCHP=4" -GW=64 -GARCH=4 -GPIPE=0 --top-module prefix_adder \
        --Mdir "$T/o$l" "$T"/rtl/*.v "$PWD/tools/check_cpu.cpp" > "$T/log" 2>&1 || { cat "$T/log"; exit 1; }
    echo "level $l: $("$T/o$l/Vprefix_adder" "$N" hunt)"
done
