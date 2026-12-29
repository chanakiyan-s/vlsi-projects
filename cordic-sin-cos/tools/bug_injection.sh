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
        printf 'CAUGHT  %-50s | %s\n' "$1" "$(grep -m1 "ERROR" <<<"$out" | sed 's/^ *ERROR *//; s/ sin=.*t=/ t=/')"
    else echo "MISSED  $1"; fi
}
bug "last bit of one angle constant wrong (step 14)" rtl/cordic_atan.v  "48'h0000A2F9836B" "48'h0000A0000000"
bug "constant 1/K rounded down instead of nearest"     rtl/cordic_gain.v "48'd1 << (47 - XF)" "48'd0 << (47 - XF)"
bug "logical shift instead of arithmetic shift"        rtl/cordic_rot.v 'y >>> i' 'y >> i'
bug "direction taken from y instead of z"              rtl/cordic_rot.v 'back = z[ZW-1]' 'back = y[XW-1]'
bug "y uses the new x instead of the old x"            rtl/cordic_rot.v 'xs   = x >>> i' 'xs   = xn >>> i'
bug "quadrant cut off instead of rounded"              rtl/cordic_fold.v "{1'b0, phase[PW-3]}" "2'b00"
bug "sine sign wrong at 90 degrees"                    rtl/cordic_unfold.v ' quad[1]            ?' '(quad[1] ^ quad[0]) ?'
bug "no rounding, guard bits just cut off"             rtl/cordic_unfold.v "yr = y + HALF" "yr = y"
bug "pipeline: quadrant not delayed with the data"     rtl/cordic_pipe.v '.quad(q[N])' '.quad(q[N-1])'
bug "pipeline: valid bits move while stalled"          rtl/cordic_pipe.v "else if (go) v[k] <= v[k-1];" "else v[k] <= v[k-1];"
bug "pipeline: result overwritten while refused"       rtl/cordic_pipe.v "if (go && v[N]) begin" "if (v[N]) begin"
bug "pipeline: ready ignores a waiting result"         rtl/cordic_pipe.v "assign in_ready = go;" "assign in_ready = 1'b1;"
bug "iterative: one rotation too few"                  rtl/cordic_iter.v "LAST = N + 1" "LAST = N"
bug "iterative: cannot accept while finishing"         rtl/cordic_iter.v "in_ready = idle || finish" "in_ready = idle"
bug "iterative: overwrites a waiting result"           rtl/cordic_iter.v "(step == LAST[5:0]) && (!out_valid || out_ready)" "(step == LAST[5:0])"
bug "iterative: a reset does not stop the counter"     rtl/cordic_iter.v "if (!rst_n)      step <= 6'd0;" "if (!rst_n)      step <= step;"
bug "oscillator: phase runs on while stalled"          rtl/cordic_nco.v "enable && core_ready)" "enable)"
bug "oscillator: phase shift added into the frequency" rtl/cordic_nco.v "acc <= acc + step" "acc <= now + step"
echo "$caught of $total bugs caught"
[ "$caught" = "$total" ]
