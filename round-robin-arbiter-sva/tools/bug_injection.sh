#!/bin/bash
# Plants one bug at a time in a temporary copy and asks three separate methods
# whether they notice it. Usage: make bugs   (your RTL is never touched)
cd "$(dirname "$0")/.." || exit 1
W=$(mktemp -d); trap 'rm -rf "$W"' EXIT
total=0
run() {     # folder: run all three methods there
    cd "$1" || exit 1
    iverilog -g2012 -o t.vvp rtl/*.v tb/*.v && vvp t.vvp +nodump +stop > sim.out 2>&1
    bash tools/run_sva.sh   > sva.out 2>&1
    bash formal/prove.sh    > formal.out 2>&1
}
bug() {     # description | file | original text | broken text
    total=$((total + 1)); local d="$W/$(printf %02d $total)"
    mkdir -p "$d"; cp -r rtl tb sva formal tools "$d/"; echo "$1" > "$d/name"
    python3 - "$d/rtl/$2" "$3" "$4" <<'P' || { echo "PATTERN NOT FOUND: $1"; exit 1; }
import sys
p, a, b = sys.argv[1:]
s = open(p).read()
if s.count(a) != 1: sys.exit(1)
open(p, "w").write(s.replace(a, b))
P
    run "$d" &
    while [ "$(jobs -rp | wc -l)" -ge "$(nproc)" ]; do wait -n; done
}
M=rr_arbiter.v; R=rr_arbiter_rotate.v; Q=wrr_arbiter.v
bug "Index: bit 1 stuck at 0"                     onehot_to_bin.v "idx[b] = |hit" "idx[b] = (b != 1) && (|hit)"
bug "RR: winner keeps the best priority"          $M '~(gnt | (gnt - ONE))' '~(gnt - ONE)'
bug "RR: no wrap-around"                          $M ': pick_any;' ': pick_hi;'
bug "RR: priority moves without a transfer"       $M 'if (gnt_valid && accept)' 'if (gnt_valid)'
bug "RR: stalled grant is not held"               $M '(LOCK != 0) && (|(req & held))' "1'b0"
bug "RR: hold not released after the transfer"    $M "held <= accept ? {N{1'b0}} : gnt" 'held <= gnt'
bug "RR: grant held after request withdrawn"      $M '(|(req & held))' '(|held)'
bug "RR: gnt_valid looks at the masked requests"  $M 'gnt_valid = |req;' 'gnt_valid = |req_hi;'
bug "RR: reset is not asynchronous"               $M 'or negedge rst_n' ''
bug "Rotate: pointer wrong when N is not 2^k"     $R "(gnt_idx == LAST) ? {IDX_W{1'b0}} : gnt_idx + INC" 'gnt_idx + INC'
bug "Rotate: wrapped half is lost"                $R 'back_hi | back_lo' 'back_lo'
bug "WRR: one transfer too many per turn"         $Q '? win_weight - WONE' '? win_weight'
bug "WRR: weight 0 underflows"                    $Q "(|win_weight) ? win_weight - WONE : {W{1'b0}}" 'win_weight - WONE'
bug "WRR: credit is never used up"                $Q 'credit <= credit - WONE' 'credit <= credit'
bug "WRR: weights ignored (plain RR)"             $Q 'has_credit && (|(req & owner))' "1'b0"
bug "WRR: lost turn continues later"              $Q 'credit <= (|win_weight)' 'if (!has_credit) credit <= (|win_weight)'
wait
printf '%-46s %-11s %-11s %s\n' "Bug" "simulation" "SVA" "formal"
caught=0
for d in "$W"/[0-9]*; do
    s=missed; a=missed; f=missed
    grep -q "TEST FAILED" "$d/sim.out"          && s=CAUGHT
    grep -q "Assertion failed" "$d/sva.out"     && a=CAUGHT
    grep -q "<-- expected PROVED" "$d/formal.out" && f=CAUGHT
    grep -q "^ERROR" "$d/formal.out"            && f=ERROR
    grep -qE "ALL TESTS PASSED|TEST FAILED|Assertion failed" "$d/sva.out" || a=ERROR
    [ "$s$a$f" != missedmissedmissed ] && caught=$((caught + 1))
    printf '%-46s %-11s %-11s %s\n' "$(<"$d/name")" $s $a $f
done
echo "$caught of $total bugs caught by at least one method"
[ "$caught" = "$total" ]
