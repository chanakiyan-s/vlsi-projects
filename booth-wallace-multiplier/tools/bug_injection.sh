#!/bin/bash
# Copies the project to a temporary folder, plants one bug at a time and checks
# that the testbench fails. Usage: make bugs   (your RTL is never touched)
# To save time it runs the 24 configurations with 4-bit and 5-bit operands, then stops
# at the first one that fails.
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
    if ! (cd "$W/p" && iverilog -g2012 -s tb_mult -Ptb_mult.LAST=23 -o t.vvp rtl/*.v tb/*.v); then echo "DOES NOT COMPILE: $1"; return; fi
    out=$(cd "$W/p" && timeout 120 vvp t.vvp +stop)
    if grep -q "TEST FAILED" <<<"$out"; then
        caught=$((caught + 1))
        printf 'CAUGHT  %-52s | %s\n' "$1" "$(grep "ERROR" <<<"$out" | head -1 | sed 's/^ *ERROR *//')"
    else echo "MISSED  $1"; fi
}
E=rtl/booth_enc.v; B=rtl/pp_booth.v; A=rtl/pp_and.v; F=rtl/full_adder.v; H=rtl/half_adder.v
C=rtl/csa_row.v; L=rtl/tree_linear.v; T=rtl/tree_wallace.v; D=rtl/tree_dadda.v; M=rtl/booth_wallace_mult.v
bug "encoder: +2 not recognised"                        $E "(t == 3'b011) || (t == 3'b100)" "(t == 3'b100)"
bug "encoder: 111 counts as negative"                   $E "t[2] && !(t[1] && t[0])" "t[2]"
bug "Booth: the +1 of negative rows is forgotten"       $B "neg[i-1]} << (2*i - 2)" "1'b0} << (2*i - 2)"
bug "Booth: the +1 lands one column too high"           $B "neg[i-1]} << (2*i - 2)" "neg[i-1]} << (2*i - 1)"
bug "Booth: odd width loses the last +1"                $B "neg[ND-1]} << (2*ND - 2)" "1'b0} << (2*ND - 2)"
bug "Booth: sign bit not inverted"                      $B "1'b1, ~m[W+1], m[W:0], 1'b0}" "1'b1, m[W+1], m[W:0], 1'b0}"
bug "Booth: constant 1 for the sign missing"            $B "1'b1, ~m[W+1], m[W:0], 1'b0}" "1'b0, ~m[W+1], m[W:0], 1'b0}"
bug "Booth: first row uses the pattern of the others"   $B "~m[W+1], m[W+1], m[W+1], m[W:0]}" "1'b0, 1'b1, ~m[W+1], m[W:0]}"
bug "AND: sign row of a not inverted"                   $A "~(a[W] & b[i])" "(a[W] & b[i])"
bug "AND: correction constant in the wrong column"      $A "1'b1} << (W+1)" "1'b1} << W"
bug "full adder (Dadda): carry misses one case"                 $F "(z & (x ^ y))" "(z & x)"
bug "half adder (Dadda): OR instead of XOR"                     $H "assign s = x ^ y;" "assign s = x | y;"
bug "carry-save row: carries not shifted"               $C "{k[N-2:0], 1'b0}" "k"
bug "carry-save row: carry misses one case"             $C "(z & (x ^ y))" "(z & x)"
bug "linear: one row added twice, one left out"         $L "y = rows[PW +: PW]" "y = rows[0 +: PW]"
bug "Wallace: left-over rows taken from the wrong place" $T "= in[3*NG*PW +: (NI%3)*PW]" "= in[0 +: (NI%3)*PW]"
bug "Dadda: carries stay in their own column"           $D "g_st[st].g_k[k-1].carry" "g_st[st].g_k[k].carry"
bug "Dadda: half adder takes the wrong bit"             $D ".x(in[3*FA]), .y(in[3*FA+1])" ".x(in[3*FA]), .y(in[3*FA])"
bug "Dadda: mask misses the last +1 of an odd width"    $M "lo = 2*i-2; hi = 2*i - 2;" "lo = 2*i-1; hi = 2*i - 2;"
bug "top: b treated as unsigned"                        $M "{b_signed & b[W-1], b}" "{1'b0, b}"
bug "top: sign flags swapped"                           $M "{a_signed & a[W-1], a}" "{b_signed & a[W-1], a}"
bug "top: addend is ignored"                            $M "+: PW] = c;" "+: PW] = {PW{1'b0}};"
bug "pipeline: tree register ignores the stall"         $M "always @(posedge clk) if (en) begin qs" "always @(posedge clk) begin qs"
bug "pipeline: a valid bit is not reset"                $M "if (!rst_n) v <= 1'b0; else if (en) v <= v1;" "if (en) v <= v1;"
echo "$caught of $total bugs caught"
[ "$caught" = "$total" ]
