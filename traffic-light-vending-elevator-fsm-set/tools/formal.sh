#!/bin/bash
# Unbounded proofs. Usage: make formal
# Traffic light and elevator: ABC "pdr" (comes with Yosys). Vending machine: k-induction with Z3 (pip install z3-solver).
cd "$(dirname "$0")/.." || exit 1
W=$(mktemp -d); trap 'rm -rf "$W"' EXIT; bad=0
R=rtl
# A name that does not exist inside the design becomes a free wire, and the proof means nothing: refuse that.
read_design() {   # top, defines, parameters, more commands
    yosys -q -p "read_verilog -sv -formal $2 $(ls $R/*.v | tr '\n' ' ') formal/$1.v; ${3:+chparam $3 $1;} prep -flatten -top $1; memory_map; opt -full; async2sync; dffunmap; $4" > "$W/y" 2>&1 || { cat "$W/y"; exit 1; }
    grep "no driver" "$W/y" && { echo "a signal name in formal/ does not exist"; exit 1; }
}
pdr() {           # result in $res: proved, clock number of a counterexample, or unknown
    read_design "$1" "$2" "$3" "setundef -undriven -zero -init; techmap; opt -fast; dfflegalize -cell \$_DFF_P_ 01; abc -g AND -fast; opt_clean; write_aiger -zinit $W/a.aig"
    yosys-abc -c "read_aiger $W/a.aig; orpos; fold; pdr -T 1500" > "$W/log"
    res=unknown; grep -q "Property proved" "$W/log" && res=proved
    grep -q "was asserted in frame" "$W/log" && res="in clock $(sed -n 's/.*in frame \([0-9]*\).*/\1/p' "$W/log")"
}
prove()  { pdr "$2" "$3" "$4"; if [ "$res" = proved ]; then echo "PROVED     $1"; else echo "FAILED     $1 ($res)"; bad=1; fi; }
refute() { pdr "$2" "$3" "$4"; if [[ "$res" == in* ]]; then echo "FOUND      $1 ($res)"; else echo "NOT FOUND  $1 ($res)"; bad=1; fi; }
smt()    { read_design "$1" "" "" "opt_clean; write_smt2 -wires $W/m.smt2"
           yosys-smtbmc -s z3 -t 6 "$W/m.smt2" > "$W/l1" 2>&1; yosys-smtbmc -s z3 -i -t 3 "$W/m.smt2" > "$W/l2" 2>&1; }
passed() { grep -q "Status: PASSED" "$1"; }

echo "== Traffic light"
prove  "never two roads open, people only with red, green then yellow, no false alarm" fv_traffic -DSAFE
prove  "binary and one-hot version give the same lamps for ever"          fv_traffic -DSAME
prove  "a side car waits 38 ticks at most, measured on the lamps"          fv_traffic -DWAIT_S
refute "the same limit one tick lower"                                    fv_traffic -DWAIT_S "-set LIM_S 37"
prove  "a pedestrian waits 41 ticks at most"                              fv_traffic -DWAIT_P
refute "the same limit one tick lower"                                    fv_traffic -DWAIT_P "-set LIM_P 40"
echo "== Elevator, car and door at any speed"
for n in 3 4; do
prove  "$n floors: stays in the shaft, moves only with a closed door, opens only at a floor" fv_elevator -DSAFE "-set N $n"
prove  "$n floors: every call is answered after $((2*n-2)) floor arrivals at most" fv_elevator -DFAIR "-set N $n"
prove  "$n floors: at most one second opening while somebody waits elsewhere" fv_elevator -DLEAVE "-set N $n"
done
refute "3 floors: 3 arrivals are enough"                                  fv_elevator -DFAIR "-set LIMIT 3"
echo "== Vending machine"
smt fv_vending
if passed "$W/l1" && passed "$W/l2"; then echo "PROVED     credit can always be paid back, coins exist, no money appears or disappears"; else echo "FAILED     vending machine"; bad=1; fi
echo "== Planted bugs"
plant() { rm -rf "$W/rtl"; cp -r rtl "$W/rtl"; R=$W/rtl
    python3 -c "import sys; p,a,b=sys.argv[1:]; s=open(p).read(); assert s.count(a)==1; open(p,'w').write(s.replace(a,b))" "$R/$1" "$2" "$3" || bad=1; }
plant traffic_light.v "if (next != state)     cnt <= 0;" "if (next != state && next != MAIN_Y) cnt <= 0;"
refute "traffic: timer not cleared before yellow"                                     fv_traffic -DSAFE
plant elevator_ctrl.v "wire ahead  = up ? above : below;" "wire ahead  = up ? above : below && !h_car;"
refute "elevator: turns round too early"                                  fv_elevator -DFAIR
plant elevator_ctrl.v "assign motor_up  = state == MOVE && up && door_closed;" "assign motor_up  = (state == MOVE || (state == CLOSING && timer > 2)) && up;"
refute "elevator: starts while the door closes"                           fv_elevator -DSAFE
plant vending_machine.v "to_box   = (coin_type == 2'd0) ? tube5  == TUBE_CAP[4:0]" "to_box   = (coin_type == 2'd0) ? tube5  >= 5'd3"
smt fv_vending
if passed "$W/l1" && passed "$W/l2"; then echo "NOT FOUND  vending: tubes too small for a refund"; bad=1; else echo "FOUND      vending: tubes too small for a refund"; fi
[ $bad = 0 ] && echo "FORMAL PASSED" || { echo "FORMAL FAILED"; exit 1; }
