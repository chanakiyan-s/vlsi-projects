#!/bin/bash
# Formal proofs with Yosys and Z3. Usage: make formal   (pip install z3-solver)
cd "$(dirname "$0")/.." || exit 1
W=$(mktemp -d); trap 'rm -rf "$W"' EXIT; bad=0
build() {   # rtl folder, top, options
    yosys -q -p "read_verilog -sv -formal $3 $(ls $1/*.v | grep -v 'sync_2ff\|clkgen_top' | tr '\n' ' ') formal/fv_mux.v formal/fv_div.v; \
        setattr -mod -unset keep_hierarchy; prep -flatten -top $2; clk2fflogic; opt_clean; dffunmap; write_smt2 -wires $W/m.smt2" > "$W/y" 2>&1 || { cat "$W/y"; exit 1; }
    grep "no driver" "$W/y" && { echo "a signal name in formal/ does not exist"; exit 1; }
}
smt() { timeout 3000 yosys-smtbmc -s z3 "$@" "$W/m.smt2" > "$W/log" 2>&1; grep -qi "Status: passed" "$W/log"; }
where() { grep -m1 -i "assert failed" "$W/log" | sed 's/.*: //'; }
prove() { build "${RTL:-rtl}" "$1" "$2"; if smt -t 12 && smt -i -t "$4"; then echo "PROVED     $3"; else echo "FAILED     $3 ($(where))"; bad=1; fi; }
refute() { if smt -t "$2"; then echo "NOT FOUND  $1"; bad=1; else echo "FOUND      $1 ($(where))"; fi; }

prove fv_mux "" "clkmux_safe, 3 inputs: one enable at most, output edges are whole-clock edges, for any clocks and any sel" 3
build rtl fv_mux "-DCOVER -DNOINV"
if smt -c -t 70; then echo "REACHED    both cover points: two clocks used one after the other, a stopped clock left"; else echo "FAILED     cover"; bad=1; fi
prove fv_div "" "clkdiv, W=3 FW=2: output equals the specification in every half clock, any ratio loaded at any time" 4
build rtl fv_mux -DCLASSIC
refute "classic mux, sel free to change at any time: both enables on" 40
bug() { rm -rf "$W/rtl"; cp -r rtl "$W/rtl"
    python3 -c "import sys; p,a,b=sys.argv[1:]; s=open(p).read(); assert s.count(a)==1; open(p,'w').write(s.replace(a,b))" "$W/rtl/$2" "$3" "$4" || { bad=1; return; }
    build "$W/rtl" "$5" -DNOINV; refute "planted bug: $1" 30; }
bug "channel released without waiting for its answer" clkmux_safe.v "WAIT_OFF: if (!my_ack || expired)" "WAIT_OFF: if (1'b1)" fv_mux
bug "enable on the rising edge" clkmux_ch.v "@(negedge clk or" "@(posedge clk or" fv_mux
bug "neg flop also used for even ratios" clkdiv.v "neg <= pos && odd" "neg <= pos" fv_div
[ $bad = 0 ] && echo "FORMAL PASSED" || { echo "FORMAL FAILED"; exit 1; }
