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
    out=$(cd "$W/p" && vvp t.vvp +stop)
    if grep -q "TEST FAILED" <<<"$out"; then
        caught=$((caught + 1))
        printf 'CAUGHT  %-50s | %s\n' "$1" "$(grep -m1 "ERROR" <<<"$out" | sed 's/^ *ERROR *//')"
    else echo "MISSED  $1"; fi
}
R=rtl/fir_round.v; D=rtl/fir_direct.v; T=rtl/fir_transposed.v; S=rtl/fir_symmetric.v; M=rtl/fir_serial.v
bug "rounding: ties always go up"                     $R "half && (rest || odd)" "half"
bug "rounding: fraction just cut off"                 $R "half && (rest || odd)" "1'b0"
bug "no clamping, the result wraps around"            $R "assign out = sat ?" "assign out = 1'b0 ?"
bug "clamps to the wrong side"                        $R "{r[RW-1], {(OW-1){!r[RW-1]}}}" "{!r[RW-1], {(OW-1){r[RW-1]}}}"
bug "direct: delay line moves on a gap in the input"  $D "else if (go && in_valid) x <= g_tap[k-1].x;" "else if (go) x <= g_tap[k-1].x;"
bug "direct: sum has too few growth bits"             $D 'AW = DW + CW + $clog2(N)' 'AW = DW + CW'
bug "direct: old samples survive a reset"             $D "if (!rst_n)              x <= {DW{1'b0}};
                    else if (go && in_valid) x <= g_tap" "if (!rst_n)              x <= x;
                    else if (go && in_valid) x <= g_tap"
bug "transposed: sums move without a new product"     $T "else if (go && v2)" "else if (go)"
bug "transposed: product register ignores a stall"    $T "if (go && v1) p" "if (v1) p"
bug "transposed: ready ignores a waiting result"      $T "assign in_ready = go;" "assign in_ready = 1'b1;"
bug "transposed: input unsigned in the product"       $T "p <= x * H;" "p <= {1'b0, x} * H;"
bug "symmetric: pre-adder loses its carry bit"        $S "pre <= g_dly[k].x + g_dly[N-1-k].x;" "pre <= DW'(g_dly[k].x + g_dly[N-1-k].x);"
bug "symmetric: centre tap counted twice (odd N)"     $S "(DW+1)'(g_dly[k].x)" "(DW+1)'(2 * g_dly[k].x)"
bug "symmetric: pairs off by one"                     $S "g_dly[k].x + g_dly[N-1-k].x" "g_dly[k].x + g_dly[N-2-k].x"
bug "symmetric: odd word of a tree level skips a clock" $S "always @(posedge clk) if (go && v[l+1]) q <= (PW+l)'" "always @(*) q = (PW+l)'"
bug "symmetric: one register stage not counted"       $S "if (go && v[LV+2])" "if (go && v[LV+1])"
bug "serial: unsigned multiply (the bug I really made)" $M ": product;" ": xr * cr;"
bug "serial: accumulator not cleared"                 $M "(b_first ? {AW{1'b0}} : acc)" "acc"
bug "serial: memory not blanked after a reset"        $M "a_blank ? {(DW+CW){1'b0}}" "1'b0 ? {(DW+CW){1'b0}}"
bug "serial: next sample accepted one clock early"    $M "in_ready = en && (!run || k == LAST)" "in_ready = en && (!run || k >= LAST - 1'b1)"
bug "serial: read pointer does not wrap"              $M "(rp == {KW{1'b0}}) ? LAST : rp - 1'b1" "rp - 1'b1"
bug "serial: waiting result overwritten"              $M "en     = !(c_v && out_valid && !out_ready)" "en     = 1'b1"
bug "serial: stops although nothing would be lost"    $M "!(c_v && out_valid && !out_ready)" "!(out_valid && !out_ready)"
echo "$caught of $total bugs caught"
[ "$caught" = "$total" ]
