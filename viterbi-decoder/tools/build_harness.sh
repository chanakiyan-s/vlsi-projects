#!/bin/sh
# build_harness.sh <out_dir> <soft_bits> [verilator -G options]
set -e
out=$1; sw=$2; shift 2
verilator --cc --exe --build -O3 -Irtl -Wno-fatal --top-module viterbi_decoder -GSW=$sw "$@" \
    -CFLAGS "-O3 -march=native -DSOFT=$sw" -Mdir "$out" -o harness rtl/*.v "$PWD/tb/harness.cpp" >"$out.log" 2>&1 \
    || { cat "$out.log"; exit 1; }
