#!/bin/bash
# Formal proof with Yosys and Z3. Usage: make formal
#   base + induction : the properties hold for ever, for any input (k-induction)
#   ends             : bounded check that every transfer ends
#   cover            : the interesting situations can really happen
#   broken RTL       : the proof must FAIL for a design with a planted bug
cd "$(dirname "$0")/.." || exit 1
W=$(mktemp -d); trap 'rm -rf "$W"' EXIT; bad=0
build() {   # rtl folder, LL, POSTED, TIMEOUT, extra define
    yosys -q -p "read_verilog -sv -formal $([ "$4" != 0 ] && echo -DWATCHDOG) $5 $1/*.v formal/fv_bridge.v; \
        chparam -set LL $2 -set POSTED $3 -set TIMEOUT $4 fv_bridge; prep -flatten -top fv_bridge; async2sync; dffunmap; \
        write_smt2 -wires $W/m.smt2" || { echo "yosys failed"; exit 1; }
}
smt() { timeout 1500 yosys-smtbmc -s z3 "$@" "$W/m.smt2" > "$W/log" 2>&1; grep -q "Status: PASSED\|Status: passed" "$W/log"; }
for c in "0 1 0" "0 0 0" "0 1 3" "1 1 0" "1 0 0" "1 1 3"; do
    set -- $c; build rtl $1 $2 $3 ""
    if smt -t 10 && smt -i -t 3; then r="PROVED (base 10 clocks, induction 3 clocks)"; else r="FAILED"; bad=1; fi
    echo "LOW_LATENCY=$1 POSTED=$2 TIMEOUT=$3  bus rules, data and order: $r"
done
for ll in 0 1; do
    build rtl $ll 1 0 -DLIVE
    if smt -t 30; then r="holds for 30 clocks"; else r="FAILED"; bad=1; fi
    echo "LOW_LATENCY=$ll every transfer ends (at most 19 wait clocks for 2 APB waits and PCLK >= HCLK/2): $r"
    build rtl $ll 1 0 -DCOVER
    if smt -c -t 25; then r="all 5 reached"; else r="FAILED"; bad=1; fi
    echo "LOW_LATENCY=$ll cover points: $r"
done
bug() { rm -rf "$W/rtl"; cp -r rtl "$W/rtl"
    python3 -c "import sys; p,a,b=sys.argv[1:]; s=open(p).read(); assert s.count(a)==1; open(p,'w').write(s.replace(a,b))" "$W/rtl/$2" "$3" "$4" || { bad=1; return; }
    build "$W/rtl" 1 1 0 ""
    if smt -t 10; then r="NOT FOUND"; bad=1; else r="found by $(grep -m1 -oE 'fv_bridge: [a-z0-9_]+' "$W/log" | cut -d' ' -f2)"; fi
    echo "broken RTL, $1: $r"; }
bug "read overtakes a waiting write" ahb_slave_if.v "&& !hwrite && !bad && !req" "&& !hwrite && !bad"
bug "PADDR loaded in every free cycle" apb_master_if.v "            if (start) begin                 // the bus keeps its value when idle
                paddr <= st_addr;" "            paddr <= st_addr; if (start) begin
               "
bug "one-cycle ERROR" ahb_slave_if.v "assign hresp = r_err1 || r_err2;" "assign hresp = r_err2;"
[ $bad = 0 ] && echo "FORMAL PASSED" || { echo "FORMAL FAILED"; exit 1; }
