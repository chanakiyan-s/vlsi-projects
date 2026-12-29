#!/bin/bash
# Copies the project to a temporary folder, plants one bug at a time and checks
# that the testbench fails. Usage: make bugs   (your RTL is never touched)
cd "$(dirname "$0")/.." || exit 1
W=$(mktemp -d); trap 'rm -rf "$W"' EXIT
caught=0; total=0
bug() {   # description | file | original text | broken text
    total=$((total + 1))
    rm -rf "$W/p"; mkdir -p "$W/p"; cp -r rtl tb "$W/p/"
    python3 - "$W/p/rtl/$2" "$3" "$4" <<'P' || { echo "PATTERN NOT FOUND: $1"; return; }
import sys
p, a, b = sys.argv[1:]
s = open(p).read()
if a and s.count(a) != 1: sys.exit(1)
open(p, "w").write(s.replace(a, b) if a else s)
P
    if ! (cd "$W/p" && iverilog -g2012 -s tb_sobel -o t.vvp rtl/*.v tb/tb_sobel.v tb/sobel_env.v); then echo "DOES NOT COMPILE: $1"; return; fi
    out=$(cd "$W/p" && timeout 200 vvp t.vvp +stop +quick)
    if [ -z "$3" ]; then
        total=$((total - 1))
        grep -q "ALL TESTS PASSED" <<<"$out" && echo "CONTROL the unchanged design passes the same quick test" || { echo "CONTROL FAILED"; exit 1; }
    elif grep -q "TEST FAILED" <<<"$out"; then
        caught=$((caught + 1))
        printf 'CAUGHT  %-52s | %s\n' "$1" "$(grep -m1 "ERROR \[" <<<"$out" | sed 's/^ *ERROR *//')"
    else echo "MISSED  $1"; fi
}
C=sobel_ctrl.v; N=sobel_window.v; M=sobel_mag.v; L=line_buffer.v; T=sobel_edge.v
bug "none" $C "" ""
bug "filter: centre row weight 1 instead of 2"             $N "{1'b0, mid2, 1'b0}" "{2'b0, mid2}"
bug "filter: Gx has the wrong sign"                        $N "\$signed({1'b0, s_r}) - \$signed({1'b0, s_l})" "\$signed({1'b0, s_l}) - \$signed({1'b0, s_r})"
bug "border: top row not replicated"                       $N "top2 ? mid2 : q2" "q2"
bug "border: bottom row uses the next frame"               $N "bot2 ? mid2 : p2" "p2"
bug "border: left column uses the line before"             $N "c_first ? sc : sl" "sl"
bug "border: right column uses the next line"              $N "wire signed [DW:0]   d_r = c_last  ? dc : dn" "wire signed [DW:0]   d_r = dn"
bug "window: last pixel of a line waits for the next line" $N "vc && (c_last || (vn && !n_first))" "vc && vn && (c_last || !n_first)"
bug "window: bubble shifts the window"                     $N "vn <= v2 && c2;" "vn <= c2;"
bug "window: cut line still produces a pixel"              $N "(vn && !n_first)" "vn"
bug "line buffer: write before read"                       $L "dout <= mem[addr];" "dout <= we ? din : mem[addr];"
bug "line buffer: line 2 gets the new pixel"               $N ".we(we1), .addr(x1), .din(q1)" ".we(we1), .addr(x1), .din(p1)"
bug "stall: line buffer 2 ignores it"                      $N ".en(go && v1)" ".en(v1)"
bug "control: last line never flushed"                     $C "(tail && !active && !sof)" "1'b0"
bug "control: size change does not wait for the flush"     $C "!flush && !resize && !cut" "!flush && !cut"
bug "control: cut in row 0 damages the frame before"       $C "tail && active && s_valid && s_user" "1'b0"
bug "control: last row uses the next frame's settings"     $C "(row0 && !sof)" "1'b0"
bug "control: first last-row pixel uses old-old settings"  $C "(row0 && !sof)" "row0"
bug "control: flush after a cut uses the wrong settings"   $C "(flush ? flush_prev : cut)" "1'b0"
bug "control: one-line images"                             $C "(h_m1 == 0) : (y == 1)" "1'b0 : (y == 1)"
bug "control: one-pixel-wide images"                       $C "sof ? (cfg_w == 1)" "sof ? 1'b0"
bug "control: illegal width accepted"                      $C "(cfg_w <= MAXW[XW-1:0])" "1'b1"
bug "control: settings read in every line"                 $C "misc_prev : misc;" "misc_prev : cfg_misc;"
bug "control: line error not reported"                     $C "err[1] <= (s_last != eol)" "err[1] <= (s_last && !eol)"
bug "strength: saturation missing"                         $M "(|scaled[MW-1:DW]) ? {DW{1'b1}} : scaled" "scaled"
bug "strength: estimate used when it is too small"         $M "est_big ? est : {1'b0, a}" "est"
bug "strength: threshold is > instead of >="               $M "mag >= m3" "mag > m3"
bug "direction: the two diagonals swapped"                 $M "{neg2, 1'b1}" "{!neg2, 1'b1}"
bug "direction: sector limit at 26.6 degrees (1/2)"        $M "({b, 7'b0} <= a53)" "({b, 1'b0} <= a)"
bug "handshake: output changes while waiting"              $M "else if (go) begin v1 <=" "else begin v1 <="
bug "handshake: ready ignores a waiting output"            $T "!m_valid || m_ready;" "1'b1;"
echo "$caught of $total bugs caught"
[ "$caught" = "$total" ]
