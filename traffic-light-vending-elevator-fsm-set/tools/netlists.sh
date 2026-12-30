#!/bin/bash
# Gate netlists for the upset experiment (make upset)
cd "$(dirname "$0")/.." || exit 1
mkdir -p synth
net() { yosys -q -p "read_verilog rtl/*.v; chparam $3 $1; synth -flatten $4 -top $1; opt_clean; rename $1 $2; write_verilog -noattr synth/$2_netlist.v" > /dev/null || exit 1; }
net traffic_top     tl_bin     "-set ONEHOT 0"
net traffic_top     tl_hot     "-set ONEHOT 1"
net vending_machine vm_default "-set N 4"
net vending_machine vm_nofsm   "-set N 4" -nofsm
