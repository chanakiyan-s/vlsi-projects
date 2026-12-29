#!/bin/bash
# Runs the library self-test, then every test on every configuration.
# Random tests run with several seeds. Coverage is merged for each configuration.
N=${N:-20000}; SEEDS=${SEEDS:-5}
#        name       DW DEPTH AF AE FWFT
CONFIGS=("d16_std    8  16   14  2  0"
         "d16_fwft   8  16   12  4  1"
         "d5_std     32  5    4  1  0"
         "d7_fwft    13  7    6  1  1"
         "d2_fwft    1   2    1  1  1"
         "d64_std    16  64   60  4  0")
DIRECTED="smoke_test fill_drain_test streaming_test boundary_test flush_test reset_test"
RANDOM_T="random_test override_test uniform_test"
fail=0; mkdir -p build sim/cov; rm -f sim/cov/*

echo "=== Mini-UVM library self-test"
verilator --binary --timing --timescale 1ns/1ps -Wno-WIDTHTRUNC -Wno-WIDTHEXPAND -Itb --top lib_selftest -Mdir build/lib \
  --output-split 0 -MAKEFLAGS "VM_PARALLEL_BUILDS=0 OPT_FAST=-O0 OPT_SLOW=-O0 OPT_GLOBAL=-O0" \
  tb/mini_uvm_pkg.sv tb/lib_selftest.sv > build/lib.log 2>&1 || { grep -A3 "%Error" build/lib.log | head; }
out=$(./build/lib/Vlib_selftest); echo "$out" | grep -v '^- '
echo "$out" | grep -q "LIBRARY PASSED" || fail=1

for c in "${CONFIGS[@]}"; do
  set -- $c
  echo "=== $1: DW=$2 DEPTH=$3 AF=$4 AE=$5 FWFT=$6"
  tools/build.sh build/$1 rtl/sync_fifo.v $2 $3 $4 $5 $6 || { fail=1; continue; }
  for t in $DIRECTED $RANDOM_T; do
    seeds=1; [[ " $RANDOM_T " == *" $t "* ]] && seeds=$SEEDS
    for s in $(seq 1 $seeds); do
      out=$(./build/$1/Vtb_top +TEST=$t +N=$N +verilator+seed+$s +COVFILE=sim/cov/$1.$t.$s.cov)
      line=$(echo "$out" | grep "^RESULT")
      if ! echo "$line" | grep -q PASSED; then echo "$out" | head -20; echo "FAILED: $1 $t seed $s"; fail=1; fi
      echo "$line" | sed "s/^RESULT/  seed $s/"
    done
  done
done
echo "=== Functional coverage"
python3 tools/merge_cov.py sim/cov || fail=1
[ $fail = 0 ] && echo "REGRESSION PASSED" || echo "REGRESSION FAILED"
exit $fail
