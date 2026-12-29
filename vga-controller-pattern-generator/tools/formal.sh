#!/bin/bash
# Proves tb/formal_timing.v with the SAT solver inside Yosys.
# usage: formal.sh [directory with the rtl]     exit code 0 = proved
R=${1:-rtl}; ok=0
run() { # name, define
  if yosys -p "read_verilog -formal $2 $R/vga_timing.v tb/formal_timing.v; prep -flatten -top formal_timing; async2sync; opt; sat -seq 2 -prove-skip 1 -prove-asserts -verify -timeout 600" 2>&1 \
     | grep -q "SAT proof finished - no model found: SUCCESS"; then echo "$1: PROVED"; else echo "$1: FAILED"; ok=1; fi
}
run "reset state is good" -DBASE
run "every step from a good state gives a good state, all legal 12-bit timings" ""
exit $ok
