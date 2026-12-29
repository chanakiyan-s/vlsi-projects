#!/bin/sh
# Decoder core in several options. FPGA cells for Xilinx 7-series (Yosys), and
# the longest register-to-register path in generic logic levels.
one() {
    name=$1; shift
    set_=$(for p in "$@"; do printf ' -chparam %s' "$(echo "$p" | tr '=' ' ')"; done)
    log=$(mktemp)
    yosys -p "read_verilog -sv rtl/*.v; hierarchy -top viterbi_decoder $set_; synth_xilinx -flatten -top viterbi_decoder -noiopad; stat" > "$log" 2>&1 || { tail -3 "$log"; exit 1; }
    c() { awk -v p="$1" '$1 ~ p && $2 ~ /^[0-9]+$/ {n[$1]=$2} END {s=0; for (k in n) s+=n[k]; print s}' "$log"; }
    lut=$(c '^LUT[1-6]$'); ff=$(c '^FD'); b36=$(c '^RAMB36'); b18=$(c '^RAMB18'); lram=$(c '^RAM[0-9]+(X|M)')
    yosys -p "read_verilog -sv rtl/*.v; hierarchy -top viterbi_decoder $set_; proc; flatten; memory -nomap; opt; techmap; opt; abc -g AND,XOR,MUX; opt_clean; ltp -noff" > "$log" 2>&1 || { tail -3 "$log"; exit 1; }
    lev=$(sed -n 's/.*(length=\([0-9]*\)).*/\1/p' "$log" | tail -1)
    printf "%-44s %7s %7s %6s %6s %8s %8s\n" "$name" "$lut" "$ff" "$b36" "$b18" "$lram" "$lev"
    rm -f "$log"
}
printf "%-44s %7s %7s %6s %6s %8s %8s\n" "decoder" "LUT" "FF" "BRAM36" "BRAM18" "LUTRAM" "levels"
one "K=7, traceback, best state (default)"
one "K=7, traceback, from state 0"             BEST=0
one "K=7, register exchange, best state"       TRACE=0
one "K=7, register exchange, from state 0"     TRACE=0 BEST=0
one "K=7, traceback, hard decision"            SW=1
one "K=5, traceback, D=32"                     K=5 GA=19 GB=29 D=32
one "K=3, traceback, D=16"                     K=3 GA=7 GB=5 D=16
one "K=9, traceback, D=64"                     K=9 GA=491 GB=369
