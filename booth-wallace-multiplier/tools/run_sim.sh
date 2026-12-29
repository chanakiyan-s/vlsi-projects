#!/bin/bash
# Builds and runs the testbench in several parts, two at a time, and adds up the results.
# Usage: make sim     Uses the current directory. Extra arguments go to the simulator
mkdir -p sim
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
part() {    # name, first and last configuration, simulator arguments
    iverilog -g2012 -Wall -Wno-timescale -s tb_mult -Ptb_mult.FIRST="$2" -Ptb_mult.LAST="$3" \
        -o "$T/$1.vvp" rtl/*.v tb/*.v > "$T/$1.log" 2>&1 && vvp "$T/$1.vvp" "${@:4}" >> "$T/$1.log" 2>&1
}
export -f part; export T
args="$*"
sed 's/ *$//' <<P | xargs -P 2 -L 1 bash -c 'part "$@"' _
1 0 26 +wave $args
2 27 29 $args
3 30 41 $args
4 42 47 $args
5 48 53 $args
6 54 59 $args
7 60 65 $args
8 66 68 $args
9 69 71 $args
P

cat "$T"/*.log | grep -vE "configurations|ALL TESTS PASSED|TEST FAILED|VCD info|finish called"
cat "$T"/*.log | awk '/configurations/{n+=$1; c+=$3; e+=$5} /ALL TESTS PASSED/{p++}
    END{printf "TOTAL: %d configurations, %d checks, %d errors\n", n, c, e
        if (p == 9 && n == 72 && e == 0) print "ALL TESTS PASSED"; else {print "TEST FAILED"; exit 1}}'
