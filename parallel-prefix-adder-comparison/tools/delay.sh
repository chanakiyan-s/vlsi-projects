#!/bin/bash
# Turns all nine 32-bit adders into gates (no optimisation of the shape) and simulates them with
# 1 ns per gate. Usage: make delay     (tools/delay.sh vcd writes sim/delay.vcd for the waveform)
cd "$(dirname "$0")/.." || exit 1
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
for a in 0 1 2 3 4 5 6 7 8; do
    yosys -q -p "read_verilog -sv rtl/*.v; chparam -set W 32 -set ARCH $a -set PIPE 0 prefix_adder; synth -noabc -flatten -top prefix_adder;
                 rename prefix_adder prefix_adder_$a; write_verilog -noattr -noexpr $T/$a.v" || exit 1
done
iverilog -g2012 -s tb_delay -o "$T/t.vvp" tb/tb_delay.v "$T"/?.v && vvp -n "$T/t.vvp" ${1:+"+$1"}
