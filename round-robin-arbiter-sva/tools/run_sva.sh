#!/bin/bash
# Compiles RTL + testbench + bound assertions with Verilator and runs them.
# Run from the project folder. The build goes to a temporary folder.
W=$(mktemp -d); trap 'rm -rf "$W"' EXIT
verilator --binary --assert --timing -Wno-fatal -Wno-lint -Wno-style -Wno-TIMESCALEMOD \
    -CFLAGS -O0 -GCFGS=3 --top-module tb_rr_arbiter --Mdir "$W" -j 2 -o vsim \
    rtl/*.v sva/rr_sva.sv tb/*.v > "$W/build.log" 2>&1 || { grep -m5 Error "$W/build.log"; exit 1; }
"$W/vsim" +nodump > "$W/run.log" 2>&1
grep -v '^- ' "$W/run.log"
if   grep -q "Assertion failed" "$W/run.log";  then echo "SVA: ASSERTION FAILED"; exit 1
elif grep -q "COVER NOT HIT" "$W/run.log";     then echo "SVA: COVER POINT MISSED"; exit 1
elif grep -q "ALL TESTS PASSED" "$W/run.log";  then echo "SVA: all assertions held, all cover points hit"
else echo "SVA: TEST FAILED"; exit 1; fi
