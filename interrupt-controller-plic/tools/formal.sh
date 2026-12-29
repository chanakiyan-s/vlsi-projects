#!/bin/bash
# Formal proof with Yosys and Z3. Usage: make formal
#   base + induction : the properties hold for ever, for any input (k-induction)
#   cover            : the interesting situations can really happen
#   broken RTL       : the proof must FAIL for a design with a planted bug
cd "$(dirname "$0")/.." || exit 1
W=$(mktemp -d); trap 'rm -rf "$W"' EXIT; bad=0
build() {   # rtl folder, PIPE, CNT_W, extra define
    yosys -q -p "read_verilog -sv -formal $([ "$3" != 0 ] && echo -DCNT) $4 $1/*.v formal/fv_plic.v; \
        chparam -set PIPE $2 -set CNT_W $3 fv_plic; prep -flatten -top fv_plic; memory_map; opt -full; async2sync; dffunmap; \
        write_smt2 -wires $W/m.smt2" > "$W/ylog" 2>&1 || { cat "$W/ylog"; exit 1; }
}
smt() { timeout 1500 yosys-smtbmc -s z3 "$@" "$W/m.smt2" > "$W/log" 2>&1; grep -q "Status: PASSED\|Status: passed" "$W/log"; }
for c in "0 1" "1 1" "2 1" "1 0"; do
    set -- $c; build rtl $1 $2 ""
    if smt -t 10 && smt -i -t 5; then r="PROVED (base 10 clocks, induction 5 clocks)"; else r="FAILED $(grep -m1 -oE 'fv_plic: [a-z0-9_]+' "$W/log")"; bad=1; fi
    echo "PIPE=$1 CNT_W=$2  claims, completions, interrupt outputs, all reads: $r"
done
build rtl 2 1 -DCOVER
if smt -c -t 32; then r="all 5 reached"; else r="FAILED"; bad=1; fi
echo "PIPE=2 cover points: $r"
bug() { rm -rf "$W/rtl"; cp -r rtl "$W/rtl"
    python3 -c "import sys; p,a,b=sys.argv[1:]; s=open(p).read(); assert s.count(a)==1; open(p,'w').write(s.replace(a,b))" "$W/rtl/$2" "$3" "$4" || { bad=1; return; }
    build "$W/rtl" 2 1 ""
    if smt -t 22; then r="NOT FOUND"; bad=1; else r="found by $(grep -m1 -oE 'fv_plic: [a-z0-9_]+' "$W/log" | cut -d' ' -f2)"; fi
    echo "broken RTL, $1: $r"; }
bug "no wait state for a claim" plic.v "PIPE < 2" "PIPE < 3"
bug "completion of a disabled source accepted" plic.v " && ctx_en[g])" ")"
bug "equal priorities: highest ID wins" plic_select.v "pr > pl" "pr >= pl && pr != 0"
[ $bad = 0 ] && echo "FORMAL PASSED" || { echo "FORMAL FAILED"; exit 1; }
