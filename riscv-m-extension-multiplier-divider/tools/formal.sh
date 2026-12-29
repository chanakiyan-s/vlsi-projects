#!/bin/bash
# Proves the unit correct for all operands and all sequences of operations, for small widths.
# Usage: make formal                    everything (about 10 minutes)
#        tools/formal.sh 6 1 1 0 1 1    one configuration: XLEN WORD MUL_ARCH DIV_ARCH SKIP FUSE
#        STAGES="base 4" LIMIT=60       only these parts; seconds allowed per part
# Needs yosys-smtbmc and a solver (SOLVER=yices: pip install yices-solver)
cd "$(dirname "$0")/.." || exit 1
prove() {   # width word mul div skip fuse
    local T S=${SOLVER:-yices} max=$(( $1 + 6 )) def depth b r=proved t0=$(date +%s.%N)
    T=$(mktemp -d)
    for b in ${STAGES:-base 0 1 2 3 4 5 6 7}; do
        def="-DFV_MAX=$max"; depth=$((max + 3))
        if [ $b = base ]; then def="$def -DFV_BASE"; depth=2; else def="$def -DFV_OP=$b"; fi
        yosys -q -p "read_verilog -sv -formal -DFORMAL $def -Iformal rtl/*.v;
            chparam -set XLEN $1 -set WORD $2 -set MUL_ARCH $3 -set DIV_ARCH $4 -set SKIP $5 -set FUSE $6 muldiv_unit;
            prep -flatten -top muldiv_unit; async2sync; opt_clean; dffunmap; write_smt2 -wires $T/m.smt2" || { r="ERROR"; break; }
        timeout "${LIMIT:-900}" yosys-smtbmc -s "$S" -t $depth "$T/m.smt2" > "$T/log" 2>&1
        grep -q "Status: PASSED" "$T/log" && continue
        grep -q "Assert failed" "$T/log" && r="COUNTEREXAMPLE (part $b)" || r="not finished (part $b)"; break
    done
    printf 'XLEN=%d WORD=%d MUL_ARCH=%d DIV_ARCH=%d SKIP=%d FUSE=%d parts %s : %s, %.0f s\n' "$@" \
        "${STAGES:-all}" "$r" "$(echo "$(date +%s.%N) - $t0" | bc)"
    rm -rf "$T"
}
export -f prove
if [ $# -gt 0 ]; then prove "$@"; exit; fi
{
    for w in 4 6; do for m in 0 1 2; do for d in 0 1 2; do for s in 0 1; do
        echo "'${STAGES:-base 0 1 2 3 4 5 6 7}' $w 1 $m $d $s 1"; done; done; done; done
    for m in 0 1 2; do echo "'base 0 1 2 3 4 5 6 7' 4 0 $m $m 1 0"; done
    for d in 0 1 2; do echo "'4 5 6 7' 8 1 1 $d 1 1"; done            # division only, multiplication is too hard
} | xargs -P "${JOBS:-$(nproc)}" -L1 bash -c 'STAGES=$0 prove "$@"' | tee /dev/stderr 2>&1 > /tmp/formal.$$
n=$(wc -l < /tmp/formal.$$); p=$(grep -c ": proved" /tmp/formal.$$); rm -f /tmp/formal.$$
echo "$p of $n configurations proved"; [ "$p" = "$n" ]
