#!/bin/bash
# Usage: tools/build.sh <outdir> <rtl file> <DW> <DEPTH> <AF> <AE> <FWFT> [C++ opt level] [extra Verilator options]
# One big C++ file instead of 600 small ones: compiles in seconds, not minutes.
OUT=$1; RTL=$2; O=${8:-1}
mkdir -p "$OUT"
if ! verilator --binary --timing --assert --trace --timescale 1ns/1ps \
    -Wno-WIDTHTRUNC -Wno-WIDTHEXPAND -Itb --top tb_top -Mdir "$OUT" \
    -GDW=$3 -GDEPTH=$4 -GAF_LEVEL=$5 -GAE_LEVEL=$6 -GFWFT=$7 --output-split 0 ${9} \
    -MAKEFLAGS "VM_PARALLEL_BUILDS=0 OPT_FAST=-O$O OPT_SLOW=-O0 OPT_GLOBAL=-O$O" \
    "$RTL" tb/mini_uvm_pkg.sv tb/fifo_env_pkg.sv tb/fifo_if.sv tb/fifo_sva.sv tb/tb_top.sv \
    > "$OUT/build.log" 2>&1; then
  grep -A3 "%Error" "$OUT/build.log" | head -20
  echo "BUILD FAILED: $OUT"; exit 1
fi
