#!/bin/bash
# Unbounded proofs with Yosys and ABC (property directed reachability).
# Usage: prove.sh            all proofs, plus those that must fail
#        prove.sh rtldir     used by the bug injection: prints only what is not proved
export LC_ALL=C
RTL=${1:-rtl}; T=$(mktemp -d); trap 'rm -rf $T' EXIT
NAME=(cdc_hs4 cdc_hs2 cdc_fifo2 cdc_pulse_fb cdc_event)
WHAT=(sequence hold early late stuck reach)
SRC="$(ls $RTL/*.v | grep -v -e cdc_sync.v -e cdc_lib_top.v | tr '\n' ' ') formal/cdc_sync_formal.v formal/formal_cdc.v"
wrong=0
one() { # kind stages pair what expected time-limit [tight]
  local f=$T/$1$2$3$4 take="1'0" sel="1'0" c0="2'b00" c1="2'b00"
  case $1 in
    0|1) take=g$1.u.take; c0=g$1.u.held_x; c1=g$1.u.held_x;;
    2)   take=g$1.u.take; sel=g$1.u.sel; c0=g$1.u.c0; c1=g$1.u.c1;;
  esac
  if ! yosys -q -p "read_verilog -sv $SRC; hierarchy -top formal_cdc -chparam KIND $1 -chparam STAGES $2 -chparam PAIR $3 -chparam WHAT $4 -chparam TIGHT ${7:-0};
    setattr -mod -unset keep_hierarchy *; proc; flatten; rename -top formal_cdc; cd formal_cdc; connect -set probe_take $take; connect -set probe_sel $sel; connect -set probe_c0 $c0; connect -set probe_c1 $c1; cd ..;
    setattr -unset keep; opt_clean; clk2fflogic; opt -full; setundef -undriven -init -zero; opt; techmap; opt; dffunmap; abc -g AND -fast; opt_clean; write_aiger -zinit $f.aig" > $f.log 2>&1; then
    echo "YOSYS ERROR"; head -5 $f.log; wrong=1; return; fi
  # generalised PDR is better at the hardest one
  local OPT="scorr; pdr"; [ $1$4 = 04 ] && OPT="scorr -F 2; pdr -g -y"
  local t0=$SECONDS r s=undecided
  r=$(timeout $6 yosys-abc -c "read_aiger $f.aig; print_stats; strash; $OPT" 2>&1)
  echo "$r" | grep -q "Property proved" && s=proved
  echo "$r" | grep -q "was asserted in frame" && s=violated
  [ -n "$DEBUG" ] && echo "$r"
  if [ $RTL != rtl ]; then [ $s = proved ] || echo "${NAME[$1]}.${WHAT[$4]} $s"; return; fi
  printf "%-13s %d stages, %-15s %-23s %-9s %4d s\n" ${NAME[$1]} $2 "$([ $3 = 1 ] && echo paired resets || echo separate resets)" "${WHAT[$4]}${7:+, limit - 1 edge}" $s $((SECONDS-t0))
  [ $s = $5 ] || { echo "   ^ expected: $5"; wrong=1; }
}
if [ -n "$ONE" ]; then one $ONE; exit; fi
if [ $RTL != rtl ]; then
  for k in ${KINDS:-0 1 2 3 4}; do for w in 0 1 2 3 4; do [ $k -gt 2 ] && [ $w = 1 -o $w = 2 ] || one $k 2 1 $w proved 60; done; done; exit
fi
echo "-- must be proved for all clocks, resets and synchroniser results"
for st in 2 3; do for k in 0 1 2 3 4; do for w in 0 1 2 3 4; do
  [ $k -gt 2 ] && [ $w = 1 -o $w = 2 ] && continue
  [ $k$w$st = 043 ] && continue             # too slow, proved for 2 stages only
  one $k $st 1 $w proved 900
done; done; done
echo "-- must be violated: the limits are exact, the proofs are not empty, separate resets are unsafe"
for k in 0 1 2; do one $k 2 1 2 violated 300 1; done
for k in 0 1 2 3 4; do one $k 2 1 3 violated 300 1; one $k 2 1 5 violated 300; done
for k in 0 1 2 3 4; do one $k 2 0 0 violated 300; done
[ $wrong = 0 ] && echo "*** ALL PROOFS AS EXPECTED ***" || echo "*** PROOF RUN FAILED ***"
