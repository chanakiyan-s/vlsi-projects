#!/bin/bash
# Size of each block for 8-bit data and 2 synchroniser stages (Yosys, simple gates).
printf "%-14s %6s %11s\n" block gates flip-flops
for t in cdc_sync cdc_reset_pair cdc_pulse cdc_pulse_fb cdc_hs4 cdc_hs2 cdc_fifo2 cdc_gray cdc_event; do
  yosys -q -p "read_verilog rtl/*.v; hierarchy -top $t; setattr -mod -unset keep_hierarchy *; synth -flatten; tee -o /dev/stdout stat" |
    awk -v t=$t '/Number of cells/ {n=$4} /_DFF|_SDFF/ {f+=$2} END {printf "%-14s %6d %11d\n", t, n-f, f}'
done
