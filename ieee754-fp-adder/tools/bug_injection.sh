#!/bin/bash
# Copies the project to a temporary folder, plants one bug at a time and checks
# that the testbench fails. Usage: make bugs   (your RTL is never touched)
cd "$(dirname "$0")/.." || exit 1
W=$(mktemp -d); trap 'rm -rf "$W"' EXIT
caught=0; total=0
bug() {   # description | file | original text | broken text
    total=$((total + 1))
    rm -rf "$W/p"; mkdir -p "$W/p/sim"; cp -r rtl tb "$W/p/"
    python3 - "$W/p/$2" "$3" "$4" <<'P' || { echo "PATTERN NOT FOUND: $1"; return; }
import sys
p, a, b = sys.argv[1:]
s = open(p).read()
if s.count(a) != 1: sys.exit(1)
open(p, "w").write(s.replace(a, b))
P
    if ! (cd "$W/p" && iverilog -g2012 -o t.vvp rtl/*.v tb/*.v); then echo "DOES NOT COMPILE: $1"; return; fi
    out=$(cd "$W/p" && timeout 120 vvp t.vvp +stop +quick)
    if grep -q "TEST FAILED" <<<"$out"; then
        caught=$((caught + 1))
        printf 'CAUGHT  %-50s | %s\n' "$1" "$(grep -m1 "ERROR" <<<"$out" | sed 's/^ *ERROR *//')"
    else echo "MISSED  $1"; fi
}
P=rtl/fp_prep.v; A=rtl/fp_align.v; N=rtl/fp_norm.v; L=rtl/fp_lzc.v; R=rtl/fp_round.v; S=rtl/fp_add_single.v; D=rtl/fp_add_dual.v; T=rtl/fp_adder.v
bug "sort: only the exponents are compared"           $P "swap = b[W-2:0] > a[W-2:0]" "swap = b[W-2:FW] > a[W-2:FW]"
bug "sort: subtract flips the sign of a, not b"       $P "l = swap ? {sb, b[W-2:0]} : a;" "l = swap ? {b[W-1], b[W-2:0]} : {a[W-1] ^ sub, a[W-2:0]};"
bug "sort: subnormals get a hidden 1"                 $P "assign little = {ns," "assign little = {1'b1,"
bug "sort: subnormal exponent counted as 0, not 1"    $P "es[0] | !ns" "es[0]"
bug "sort: x - x is +0 in every rounding mode"        $P "(rm == RDN) : l[W-1]" "1'b0 : l[W-1]"
bug "sort: inf - inf is not invalid"                  $P "l_snan || s_snan || inf_minus_inf" "l_snan || s_snan"
bug "sort: signalling NaN in the smaller slot missed" $P "(l_snan || s_snan ||" "(l_snan ||"
bug "align: sticky bit missing"                       $A "|w[P-1:0]" "1'b0"
bug "align: long shifts wrap around"                  $A "(d32 > MAX) ? MAXC : d32[CW-1:0]" "d32[CW-1:0]"
bug "normalise: exponent runs below 1"                $N "(want > room) ? room : want" "want"
bug "leading zeros: halves swapped"                   $L "zh ? cl : ch" "zh ? ch : cl"
bug "round: ties always go up"                        $R "guard && (rest || odd)" "guard"
bug "round: RMM treats a tie like RNE"                $R "(rm == RMM) ? guard  " "(rm == RMM) ? guard && (rest || odd)"
bug "round: RDN ignores the sign"                     $R "sign  && inexact" "inexact"
bug "round: carry does not reach the exponent"        $R "{ef, sig[FW+2:3]} + {{(EW+FW-1){1'b0}}, up}" "{ef, sig[FW+2:3] + {{(FW-1){1'b0}}, up}}"
bug "round: overflow gives infinity when RTZ"         $R "(rm == RTZ) || (rm == RDN && !sign)" "(rm == RDN && !sign)"
bug "round: overflow does not set inexact"            $R "(inexact || of)" "inexact"
bug "single: sticky lost when the sum carries"        $S "|sum3[1:0]}" "sum3[1]}"
bug "dual: sticky lost when the sum carries"          $D "|sum[1:0]}" "sum[1]}"
bug "dual: near path also used for difference 2"      $D "!(|diff1[EW-1:1])" "(diff1 <= 2)"
bug "dual: far path does not shift left after borrow" $D "es2 && !sum[FW+3]" "1'b0"
bug "dual: one-place alignment missing"               $D "diff1[0] ? {1'b0, small1} : {small1, 1'b0}" "{small1, 1'b0}"
bug "handshake: ready ignores a waiting result"       $T "assign in_ready = go;" "assign in_ready = 1'b1;"
bug "handshake: a register ignores the stall"         $D "always @(posedge clk) if (go) begin result" "always @(posedge clk) begin result"
echo "$caught of $total bugs caught"
[ "$caught" = "$total" ]
