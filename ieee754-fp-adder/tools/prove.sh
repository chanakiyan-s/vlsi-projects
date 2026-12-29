#!/bin/bash
# Formal proofs with Yosys and ABC. No simulation: each result holds for EVERY input.
# Usage: make prove   (about 2 minutes)
cd "$(dirname "$0")/.." || exit 1
W=$(mktemp -d); trap 'rm -rf "$W"' EXIT
ok=0; total=0

# miter EW FW DUAL SPEC file [rtl folder]: writes the circuit "do the two sides differ?"
miter() {
    local w="write_aiger $5.aig; write_aiger -ascii -symbols $5.aag"
    yosys -q -p "read_verilog -sv ${6:-rtl}/*.v formal/fp_spec.v formal/fp_miter.v
        chparam -set EW $1 -set FW $2 -set DUAL $3 -set SPEC $4 fp_miter; hierarchy -top fp_miter
        proc; flatten; opt; opt_clean; dffunmap; techmap -map formal/ff2wire.v; opt; opt_clean
        select -assert-none t:\$*ff*; techmap; opt; aigmap; $w" || exit 1
}
cec() { yosys-abc -c "read_aiger $1; &get; &cec -m -C 10000000" 2>&1; }
report() {   # description | result (1 = proved)
    total=$((total + 1)); [ "$2" = 1 ] && ok=$((ok + 1))
    printf '%-7s %s (%s s)\n' "$([ "$2" = 1 ] && echo PROVED || echo FAILED)" "$1" "$SECONDS"
}
whole() {    # description EW FW DUAL SPEC
    SECONDS=0; miter "$2" "$3" "$4" "$5" "$W/m"
    report "$1" "$(cec "$W/m.aig" | grep -c "^Networks are equivalent")"
}

echo "-- adder = specification"
whole "FP8 E5M2, dual path"       5 2 1 1
whole "FP8 E5M2, single path"     5 2 0 1
# too hard in one piece, easy in 1024 pieces: one for each pair of exponents
SECONDS=0; miter 5 10 1 1 "$W/m"; mkdir "$W/c"
n=$(python3 tools/split_aig.py "$W/m.aag" 5 10 "$W/c") || exit 1
for f in "$W"/c/*.aig; do echo "read_aiger $f; &get; &cec -m -C 10000000"; done > "$W/run.abc"
p=$(yosys-abc -f "$W/run.abc" 2>&1 | grep -c "^Networks are equivalent")
report "float16, dual path: $p of $n cases" "$([ "$n" = 1024 ] && [ "$p" = "$n" ] && echo 1)"

echo "-- dual path = single path"
whole "float16"   5 10 1 0
whole "bfloat16"  8  7 1 0
whole "float32"   8 23 1 0
whole "float64"  11 52 1 0

echo "-- the method must be able to fail: sticky bit damaged in a copy"
cp -r rtl "$W/bad"; sed -i 's/|sum\[1:0\]}/sum[1]}/' "$W/bad/fp_add_dual.v"
cmp -s rtl/fp_add_dual.v "$W/bad/fp_add_dual.v" && { echo "bug not planted"; exit 1; }
SECONDS=0; miter 8 23 1 0 "$W/m" "$W/bad"
total=$((total + 1))
if cec "$W/m.aig" | grep -q "NOT EQUIVALENT"; then ok=$((ok + 1)); echo "FOUND   float32, a difference exists"; else echo "MISSED"; fi
echo "$ok of $total as expected"
[ "$ok" = "$total" ]
