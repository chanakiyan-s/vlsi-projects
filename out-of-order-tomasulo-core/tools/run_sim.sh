#!/bin/bash
# Random programs in lockstep with the reference model, for many sizes of the core, then the
# exact timing tests. Uses Verilator. Usage: run_sim.sh [programs per configuration]
cd "$(dirname "$0")/.." || exit 1
N=${1:-1000}; W=$(mktemp -d); trap 'rm -rf "$W"' EXIT; fail=0
build() {  # directory, parameters
    local d=$1; shift
    verilator --binary --timing -j 0 -O3 --x-assign unique --x-initial unique -Wno-fatal -Wno-lint -Wno-style \
        -Irtl -Itb --top-module tb_ooo_core --Mdir "$W/$d" "$@" rtl/*.v tb/*.v -o t > "$W/$d.log" 2>&1 \
        || { grep Error "$W/$d.log"; echo "BUILD FAILED"; exit 1; }
}
#      ROB_AW ALU_RS MD_RS LSQ_AW LBUF CKPTS BHT_AW INORDER
while read -r r a m l b c h i; do
    [ -z "$r" ] && continue
    build x -GROB_AW="$r" -GALU_RS="$a" -GMD_RS="$m" -GLSQ_AW="$l" -GLBUF="$b" -GCKPTS="$c" -GBHT_AW="$h" -GINORDER="$i"
    echo "== ROB $((1<<r)), stations $a+$m, load/store queue $((1<<l)), $b loads in flight, $c checkpoints, $([ "$i" = 1 ] && echo "in-order issue" || echo "out of order")"
    "$W/x/t" +seeds="$N" +verilator+seed+"$((r*7+l))" | grep -v finish | tee "$W/out"
    grep -q "TEST PASSED" "$W/out" || fail=1
    rm -rf "$W/x"
done <<'CFG'
4 4 2 3 4 4 6 0
4 4 2 3 4 0 6 0
4 4 2 3 4 4 6 1
4 4 2 3 4 1 6 0
5 8 4 4 8 8 6 0
6 12 6 4 8 6 8 0
3 2 2 2 2 2 4 0
2 2 2 2 1 4 4 0
3 3 2 3 3 0 2 0
5 2 2 2 1 3 6 0
CFG
echo "== exact timing, default configuration"
build t; "$W/t/t" +timing=1 | grep -v finish | tee "$W/out"
grep -q "TEST PASSED" "$W/out" || fail=1
[ $fail = 0 ] && echo "ALL CONFIGURATIONS PASSED" || { echo "SOME CONFIGURATION FAILED"; exit 1; }
