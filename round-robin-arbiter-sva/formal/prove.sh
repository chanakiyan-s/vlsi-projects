#!/bin/bash
# Proves the properties for ALL input sequences of ANY length.
#   Undefined bits become free inputs, so a proof covers every value of them.
#   Yosys turns RTL + assertions into an and-inverter graph (AIGER), then
#   yosys-abc runs PDR (property directed reachability, also called IC3).
# Usage: make formal
cd "$(dirname "$0")/.." || exit 1
W=$(mktemp -d); trap 'rm -rf "$W"' EXIT
fail=0
prove() {   # expected (PROVED|FAILS) | top | parameters | description
    local a="$W/m.aig" p="" kv out t0 res
    for kv in $3; do p="$p -chparam ${kv%=*} ${kv#*=}"; done
    t0=$(date +%s.%N)
    yosys -q -p "read_verilog -formal rtl/*.v formal/$2.v; hierarchy -check -top $2 $p;
        proc; flatten; opt -full; async2sync; 
        techmap; opt -fast; dffunmap; setundef -anyseq; abc -g AND -fast; opt_clean;
        write_aiger -zinit $a" > "$W/y.log" 2>&1 || { tail -5 "$W/y.log"; fail=1; echo "ERROR   $4"; return; }
    out=$(timeout 300 yosys-abc -c "read_aiger $a; pdr" 2>&1)
    if   grep -q "Property proved" <<<"$out"; then res=PROVED
    elif grep -q "was asserted in frame" <<<"$out"; then
        res=FAILS
    else res=UNKNOWN; fi
    printf '%-7s %6.1fs  %s' "$res" "$(echo "$(date +%s.%N) - $t0" | bc)" "$4"
    [ "$res" = FAILS ] && printf '  (counterexample: %s clocks)' \
        "$(( $(sed -n 's/.*asserted in frame \([0-9]*\).*/\1/p' <<<"$out" | head -1) + 1 ))"
    [ "$res" = "$1" ] && echo || { echo "   <-- expected $1"; fail=1; }
}
ALL="grant rules, stable stall, bounded wait"
prove PROVED f_arb "KIND=0 N=4 LOCK=1"  "rr_arbiter N=4 LOCK=1: $ALL"
prove PROVED f_arb "KIND=1 N=4 LOCK=1"  "rr_arbiter_rotate N=4 LOCK=1: $ALL"
prove PROVED f_arb "KIND=2 N=3 W=2 LOCK=1" "wrr_arbiter N=3 W=2 LOCK=1: $ALL"
prove PROVED f_equiv "PAIR=0 N=4"       "mask == rotate, N=4"
prove PROVED f_equiv "PAIR=1 N=4"       "mask == weighted with weights 0/1, N=4"
prove PROVED f_arb "KIND=0 N=4 LOCK=0"  "rr_arbiter N=4 LOCK=0: grant rules, bounded wait"
prove PROVED f_arb "KIND=1 N=5 LOCK=1"  "rr_arbiter_rotate N=5 (not a power of two): $ALL"
prove PROVED f_arb "KIND=0 N=8 LOCK=1"  "rr_arbiter N=8 LOCK=1: $ALL"
prove PROVED f_arb "KIND=2 N=4 W=2 LOCK=1" "wrr_arbiter N=4 W=2 LOCK=1: $ALL"
prove PROVED f_equiv "PAIR=0 N=5"       "mask == rotate, N=5"
prove PROVED f_equiv "PAIR=0 N=8"       "mask == rotate, N=8"
# The bounds are exact: with a bound one lower, a counterexample must exist.
prove FAILS f_arb "KIND=0 N=4 LOCK=1 TIGHT=1"     "rr_arbiter N=4 with waiting bound N-2 (must fail)"
prove FAILS f_arb "KIND=2 N=3 W=2 LOCK=1 TIGHT=1" "wrr_arbiter N=3 with bound lowered by 1 (must fail)"
[ $fail = 0 ] && echo "ALL PROOFS AS EXPECTED" || echo "PROOF RUN FAILED"
exit $fail
