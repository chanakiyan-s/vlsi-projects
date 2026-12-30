#!/bin/bash
# Proves for ALL inputs that every adder equals one plus sign (tb/golden.v).
#  - without registers: Yosys builds one circuit that says "they differ", ABC proves it is always 0
#  - with registers: a proof by induction, each step is one clock. The first PIPE steps only fill
#    the registers, because the proof starts from an unknown state (Yosys sat)
# Usage: make formal
cd "$(dirname "$0")/.." || exit 1
R=${RTL:-rtl}
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
NAMES=(ripple carry-skip carry-select Sklansky Kogge-Stone Brent-Kung Han-Carlson Ladner-Fischer Knowles)
miter() {   # W ARCH PIPE KF B
    echo "read_verilog -sv $R/*.v tb/golden.v; chparam -set W $1 -set ARCH $2 -set PIPE $3 -set KF $4 -set B $5 prefix_adder;
          chparam -set W $1 -set PIPE $3 golden; hierarchy -check; proc; flatten; opt_clean;
          miter -equiv -flatten golden prefix_adder m; hierarchy -top m; flatten; opt_clean"
}
comb() {    # prints proved / DIFFERENT
    yosys -q -p "$(miter "$1" "$2" 0 "$3" "$4"); techmap; opt; aigmap; write_aiger $T/m.aig" > "$T/y.log" 2>&1 || { echo "FAILED TO RUN"; return; }
    out=$(yosys-abc -c "read $T/m.aig; strash; iprove" 2>&1)
    if grep -qiE "UNSAT" <<<"$out"; then echo proved; elif grep -qi "SAT" <<<"$out"; then echo DIFFERENT; else echo UNKNOWN; fi
}
seq() {
    if yosys -p "$(miter "$1" "$2" "$3" "$4" "$5"); async2sync; opt_clean; sat -tempinduct -seq $(($3 + 1)) -maxsteps 20 -prove trigger 0 -verify m" > "$T/y.log" 2>&1
    then echo proved; else echo DIFFERENT; fi
}
if [ -n "$1" ]; then "$@"; exit; fi

bad=0; total=0
say() { total=$((total + $2)); [ "$3" = 0 ] || bad=$((bad + $3)); echo "$1"; }
WIDTHS=$(command seq 1 40; echo 48 53 63 64 65 100 127 128)
echo "Combinational, W = 1 to 40, 48, 53, 63, 64, 65, 100, 127, 128:"
for a in 0 1 2 3 4 5 6 7 8; do
    n=0; f=0; s=$SECONDS
    for w in $WIDTHS; do
        r=$(comb $w $a 1 4); n=$((n+1)); [ "$r" = proved ] || { f=$((f+1)); echo "  W=$w ${NAMES[$a]}: $r"; }
    done
    say "$(printf '  %-15s %d widths, %d not proved (%d s)' "${NAMES[$a]}" $n $f $((SECONDS-s)))" $n $f
done
n=0; f=0
for kf in 0 2 3 4 5 6; do for w in 7 16 32 53 64; do r=$(comb $w 8 $kf 4); n=$((n+1)); [ "$r" = proved ] || f=$((f+1)); done; done
say "  Knowles, 2^KF columns share a wire, KF = 0, 2 to 6: $n configurations, $f not proved" $n $f
n=0; f=0
for a in 1 2; do for b in 1 2 3 5 8 16; do for w in 7 16 32 64; do r=$(comb $w $a 1 $b); n=$((n+1)); [ "$r" = proved ] || f=$((f+1)); done; done; done
say "  carry-skip and carry-select, block size 1 to 16: $n configurations, $f not proved" $n $f
echo "With registers, W = 8 and 16, PIPE = 1, 2, 3:"
n=0; f=0
for a in 0 1 2 3 4 5 6 7 8; do for p in 1 2 3; do for w in 8 16; do
    r=$(seq $w $a $p 1 4); n=$((n+1)); [ "$r" = proved ] || { f=$((f+1)); echo "  W=$w PIPE=$p ${NAMES[$a]}: $r"; }
done; done; done
say "  $n configurations, $f not proved" $n $f
echo "$((total - bad)) of $total proofs done"
[ $bad = 0 ]
