#!/bin/bash
# Gates and logic depth of the two codes, mapped to 2-input gates (Yosys + ABC).
# textbook = Hamming with the overall parity worked out after the other check bits.
cd "$(dirname "$0")/.."
meas() { # top K CW HSIAO  -> "gates depth"
  yosys -p "read_verilog -Irtl rtl/ecc_enc.v rtl/ecc_dec.v tools/codec_path.v; chparam -set K $2 -set CW $3 -set HSIAO $4 $1" \
        -p "synth -noabc -flatten -top $1" -p "abc -g AND,OR,XOR,NAND,NOR,XNOR -script +strash;balance;map" \
        -p "opt_clean; stat; ltp -noff" 2>&1 |
  awk '/Number of cells:/ {g=$4} /Longest topological path/ {match($0,/length=[0-9]+/); l=substr($0,RSTART+7,RLENGTH-7)} END {printf "%s %s", g, l}'
}
printf "%-5s %-8s | %-14s | %-24s\n" bits code "encoder" "check + correct path"
printf "%-5s %-8s | %6s %7s | %6s %7s\n" "" "" gates depth gates depth
for s in "8 5" "16 6" "32 7" "64 8" "128 9"; do for h in 0 1; do
  set -- $s; e=($(meas ecc_enc $1 $2 $h)); p=($(meas codec_path $1 $2 $h))
  printf "%-5s %-8s | %6s %7s | %6s %7s\n" $1 $([ $h = 1 ] && echo Hsiao || echo Hamming) ${e[0]} ${e[1]} ${p[0]} ${p[1]}
done
  e=($(meas book_enc $1 $2 0)); printf "%-5s %-8s | %6s %7s |\n" $1 "textbook" ${e[0]} ${e[1]}
done
