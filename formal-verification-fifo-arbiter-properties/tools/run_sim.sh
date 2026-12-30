#!/bin/bash
# Random and directed simulation of the three designs for many sizes (Icarus Verilog).
# The checker of the formal proofs runs inside every simulation too.
cd "$(dirname "$0")/.." || exit 1
W=$(mktemp -d); trap 'rm -rf "$W"' EXIT; fail=0; runs=0; checks=0
sim() {  # device, parameters
    local d=$1 o p a=(); shift
    for p in "$@"; do a+=("-Ptb_$d.$p"); done
    iverilog -g2012 -Wall -Iformal -s "tb_$d" -o "$W/t" "${a[@]}" -Ptb_"$d".CLOCKS=200000 \
        rtl/*.v "formal/${d}_checker.v" "tb/tb_$d.v" 2>&1 | grep -v "timescale" ; o=$(vvp -n "$W/t" | grep -v finish)
    grep -m5 -E "ERROR|PROPERTY" <<<"$o"
    grep -E "clocks" <<<"$o" | grep -v ERROR
    runs=$((runs + 1)); checks=$((checks + $(grep -o '[0-9]* checks' <<<"$o" | cut -d' ' -f1)))
    if ! grep -q "TB PASSED" <<<"$o" || grep -q "PROPERTY FAILED" <<<"$o"; then fail=1; echo "  FAILED"; fi
}
for c in "1 1" "1 2" "8 1" "8 2" "8 3" "8 4" "8 5" "8 7" "8 8" "8 16" "13 12" "32 64"; do set -- $c; sim fifo DW="$1" DEPTH="$2"; done
for n in 1 2 3 4 5 8 13 16; do sim arb N="$n"; done
for c in "1 8 2" "2 1 2" "2 8 1" "3 8 3" "4 8 4" "5 16 2" "8 32 8"; do set -- $c; sim merge N="$1" DW="$2" DEPTH="$3"; done
echo "$runs simulations, $checks checks, formal checkers silent in all of them"
[ $fail = 0 ] && echo "TEST PASSED" || { echo "TEST FAILED"; exit 1; }
