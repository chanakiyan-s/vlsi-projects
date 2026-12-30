#!/bin/bash
# Runs the C programs on differently configured cores. Every run is also checked against the
# reference model and against the result of the same program on this computer.
cd "$(dirname "$0")/.." || exit 1
W=$(mktemp -d); trap 'rm -rf "$W"' EXIT; bad=0; runs=0
build() {
    verilator --binary --timing -j 0 -O3 -Wno-fatal -Wno-lint -Wno-style -Irtl -Itb --top-module tb_ooo_core \
        --Mdir "$W/$1" "${@:2}" rtl/*.v tb/*.v -o t > "$W/$1.log" 2>&1 || { echo "BUILD FAILED"; exit 1; }
}
one() {    # build, program, latency -> sets CLK, INS, MIS, BRA
    local o exp; o=$("$W/$1/t" +hex="sw/$2.hex" +lat="$3")
    exp=$(awk -v p="$2" '$1==p {print $2}' sw/expected.txt)
    read -r _ got _ INS _ CLK _ _ _ MIS _ BRA <<<"$(grep RESULT <<<"$o")"
    runs=$((runs + 1))
    if [ "$got" != "$exp" ] || ! grep -q "TEST PASSED" <<<"$o"; then bad=$((bad + 1)); echo "WRONG RESULT: $1 $2 $3"; fi
}
ratio() { awk -v a="$1" -v b="$2" 'BEGIN { printf "%.2f", a / b }'; }
P="matmul triad list sieve sort fib crc divide"
build ooo; build ino -GINORDER=1
echo "Instructions per clock (IPC), ROB 16. In order: an instruction waits in dispatch for its operands."
printf '%-8s %8s | %8s %8s %7s | %8s %8s %7s\n' program instr "in-order" "o-o-o" faster "in-order" "o-o-o" faster
printf '%-8s %8s | %25s | %25s\n' "" "" "memory latency 1" "memory latency 10"
for p in $P; do
    line=$(printf '%-8s' "$p"); k=0
    for l in 1 10; do
        one ino "$p" $l; i=$CLK; one ooo "$p" $l; o=$CLK
        [ $k = 0 ] && line+=$(printf ' %8d' "$INS"); k=1
        line+=$(printf ' | %8s %8s %6sx' "$(ratio "$INS" "$i")" "$(ratio "$INS" "$o")" "$(ratio "$i" "$o")")
    done
    echo "$line"
done
one ooo selfmod 1; one ino selfmod 1
sweep() {  # title, name:parameters ...
    local title=$1; shift
    echo; echo "$title"; printf '%-8s' program
    for c in "$@"; do printf ' %8s' "${c%%:*}"; done; echo
    for c in "$@"; do local n=${c%%:*}; [ -d "$W/$n" ] || build "$n" ${c#*:}; done
    for p in $P; do
        printf '%-8s' "$p"
        for c in "$@"; do one "${c%%:*}" "$p" 10; printf ' %8s' "$(ratio "$INS" "$CLK")"; done; echo
    done
}
sweep "IPC and size of the reorder buffer, latency 10 (stations 8+4, load/store queue 16, 8 loads, 8 checkpoints)" \
    "R4:-GROB_AW=2 -GALU_RS=8 -GMD_RS=4 -GLSQ_AW=4 -GLBUF=8 -GCKPTS=8" \
    "R8:-GROB_AW=3 -GALU_RS=8 -GMD_RS=4 -GLSQ_AW=4 -GLBUF=8 -GCKPTS=8" \
    "R16:-GROB_AW=4 -GALU_RS=8 -GMD_RS=4 -GLSQ_AW=4 -GLBUF=8 -GCKPTS=8" \
    "R32:-GROB_AW=5 -GALU_RS=8 -GMD_RS=4 -GLSQ_AW=4 -GLBUF=8 -GCKPTS=8" \
    "R64:-GROB_AW=6 -GALU_RS=8 -GMD_RS=4 -GLSQ_AW=4 -GLBUF=8 -GCKPTS=8"
sweep "IPC and number of branch checkpoints, latency 10, ROB 16, stations 8+2 (C0: recover when the branch commits)" \
    "C0:-GCKPTS=0 -GALU_RS=8" "C1:-GCKPTS=1 -GALU_RS=8" "C2:-GCKPTS=2 -GALU_RS=8" "C4:-GCKPTS=4 -GALU_RS=8" "C8:-GCKPTS=8 -GALU_RS=8"
echo; echo "$runs runs, $bad wrong"
[ $bad = 0 ] && echo "TEST PASSED" || echo "TEST FAILED"
