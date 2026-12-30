#!/bin/bash
# Copies the project to a temporary folder, plants one bug at a time and checks that the
# testbench fails. Usage: make bugs   (your RTL is never touched)
# Each bug runs in a few configurations (width:pipeline), and stops at the first that fails.
cd "$(dirname "$0")/.." || exit 1
W=$(mktemp -d); trap 'rm -rf "$W"' EXIT
caught=0; total=0
plant() {   # file | original text | broken text
    rm -rf "$W/p"; mkdir -p "$W/p"; cp -r rtl tb "$W/p/"
    python3 - "$W/p/$1" "$2" "$3" <<'P'
import sys
p, a, b = sys.argv[1:]
s = open(p).read()
if s.count(a) != 1: sys.exit(1)
open(p, "w").write(s.replace(a, b))
P
}
bug() {     # description | file | original text | broken text
    total=$((total + 1))
    plant "$2" "$3" "$4" || { echo "PATTERN NOT FOUND: $1"; return; }
    for c in 13:0 13:3 13:1 1:3 32:2; do
        iverilog -g2012 -s tb_adder -Ptb_adder.W=${c%:*} -Ptb_adder.PIPE=${c#*:} -Ptb_adder.NRND=1500 \
            -o "$W/t.vvp" "$W"/p/rtl/*.v "$W/p/tb/tb_adder.v" || { echo "DOES NOT COMPILE: $1"; return; }
        out=$(timeout 200 vvp -n "$W/t.vvp")
        if grep -q "TEST FAILED" <<<"$out"; then
            caught=$((caught + 1))
            printf 'CAUGHT  %-58s | W=%-2s PIPE=%s, %s\n' "$1" ${c%:*} ${c#*:} "$(grep ERROR <<<"$out" | head -1 | sed 's/^ *ERROR *//; s/  */ /g')"
            return
        fi
    done
    echo "MISSED  $1"
}
harmless() {    # a change that looks like a bug but is not: the formal proof must still pass
    plant "$2" "$3" "$4" || { echo "PATTERN NOT FOUND: $1"; return; }
    r=""; for a in 3 4 5 6 7 8; do r+="$(RTL=$W/p/rtl bash tools/formal.sh comb 32 $a 1 4) "; done
    if [ "$(tr ' ' '\n' <<<"$r" | sort -u | tr -d '\n')" = proved ]; then echo "PROVED EQUAL  $1"; else echo "NOT EQUAL     $1: $r"; caught=-99; fi
}
C=rtl/pg_cell.v; N=rtl/prefix_net.v; S=rtl/simple_net.v; A=rtl/prefix_adder.v
bug "cell: generate ignores the upper propagate"             $C "(p_hi & g_lo)" "g_lo"
bug "cell: generate uses the lower propagate"                $C "(p_hi & g_lo)" "(p_lo & g_lo)"
bug "cell: group propagate is OR instead of AND"             $C "p_hi & p_lo;" "p_hi | p_lo;"
bug "cell: group propagate forgets the lower half"           $C "assign p = p_hi & p_lo;" "assign p = p_hi;"
bug "network: gray cell used where p is still needed"        $N "low(l - 1, S) == 0" "low(l - 1, S) <= 1"
bug "Sklansky: joins one column too low"                     $N "3: if ((i >> l) % 2 == 1) src = ((i >> l) << l) - 1;" "3: if ((i >> l) % 2 == 1) src = ((i >> l) << l) - ((l > 0) ? 2 : 1);"
bug "Kogge-Stone: one wrong wire in the last level"          $N "4: if (i >= s) src = i - s;" "4: if (i >= s) src = (l == L-1 && i == W-1) ? i - s - 1 : i - s;"
bug "Kogge-Stone: cell missing where the group is complete"  $N "4: if (i >= s)" "4: if (i > s)"
bug "Brent-Kung: going down, blocks right at the edge missed" $N "i >= 2*k) src" "i > 3*k) src"
bug "Brent-Kung: down levels in the wrong order"             $N "k = 1 << (2*L - 2 - l);" "k = 1 << (l - L);"
bug "Brent-Kung: one level too few"                          $N "2*L - 1 :" "2*L - 2 :"
bug "Han-Carlson: even bits take the carry two below"        $N "6: if (l == L) begin if (i % 2 == 0 && i > 0) src = i - 1;" "6: if (l == L) begin if (i % 2 == 0 && i > 0) src = i - 2;"
bug "Han-Carlson, Ladner-Fischer: last level missing"        $N "? L + 1 : L;" "? L : L;"
bug "Ladner-Fischer: joins with an even column"              $N "7: if (l == L) begin if (i % 2 == 0 && i > 0) src = i - 1; end
                   else if (i % 2 == 1 && (i >> l) % 2 == 1) src = ((i >> l) << l) - 1;" "7: if (l == L) begin if (i % 2 == 0 && i > 0) src = i - 1; end
                   else if (i % 2 == 1 && (i >> l) % 2 == 1) src = ((i >> l) << l) - ((l > 1) ? 2 : 1);"
bug "Knowles: shared wire leaves a gap of one bit"           $N "(1 << m) - 1 - s;" "(1 << m) - 2 - s + (m == 0);"
bug "network: middle register one level late for p"          $N "assign po = pq;" "assign po = pn;"
bug "network: 1-bit adder has no middle register"            $N "assign c[i] = cq;" "assign c[i] = lv[NL].col[i].go;"
bug "ripple: carry starts at 1"                              $S "ripple(bg, bp, 1'b0);" "ripple(bg, bp, 1'b1);"
bug "carry-skip: skips although one bit does not pass"       $S "((&bp) & blk[k-1].co)" "((|bp) & blk[k-1].co)"
bug "carry-skip: skip path missing"                          $S "c0[N-1] | ((&bp) & blk[k-1].co);" "c0[N-1];"
bug "carry-select: block carry not selected"                 $S "blk[k-1].co ? c1[N-1] : c0[N-1];" "c0[N-1];"
bug "carry-select: the two answers swapped"                  $S "blk[k-1].co ? c1 : c0;" "blk[k-1].co ? c0 : c1;"
bug "top: carry-in does not check the propagate of bit 0"    $A "p[0] & cin0}" "cin0}"
bug "top: subtraction does not invert b"                     $A "b ^ {W{sub}}" "b"
bug "top: sum uses the carry out of its own bit"             $A "p1 ^ cc[W-1:0]" "p1 ^ cc[W:1]"
bug "top: overflow is the carry out"                         $A "cc[W] ^ cc[W-1];" "cc[W];"
bug "top: zero flag ignores the carry-in"                    $A "(t << 1) | {{(W-1){1'b0}}, cin0}" "(t << 1)"
bug "top: zero flag looks at generate instead of a|b"        $A "wire [W-1:0] t = a0 | b0;" "wire [W-1:0] t = a0 & b0;"
bug "pipeline: carry-in not delayed with the network"        $A "{p1, cin1, z1, v1} = {pq, cq, zq, vq}" "{p1, cin1, z1, v1} = {pq, cin0, zq, vq}"
bug "pipeline: middle valid bit is not reset"                $A "if (!rst_n) vq <= 1'b0; else vq <= v0;" "vq <= v0;"
echo "$caught of $total bugs caught"
echo
echo "Changes that look wrong but are not (formal proof, 32 bits, all six prefix networks):"
harmless "propagate as a|b instead of a^b inside the network"  $A ".KF(KF), .REG(PIPE >= 3)) u_net (.clk(clk), .g(gin), .p(p)" ".KF(KF), .REG(PIPE >= 3)) u_net (.clk(clk), .g(gin), .p(t)"
harmless "only black cells, p worked out everywhere"           $N "low(l - 1, S) == 0" "0"
[ "$caught" = "$total" ]
