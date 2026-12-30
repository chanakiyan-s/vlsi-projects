#!/bin/bash
# Unbounded proofs (temporal induction, Yosys SAT) of the trusted design. Start state: all
# registers 0, which is the reset state of this design.
# Usage: prove.sh [rtl directory] [core] [guard]
RTL=${1:-rtl}; shift; WHAT=${*:-core guard}; T=$(mktemp -d); trap 'rm -rf $T' EXIT; bad=0
for m in $WHAT; do
  sed '$d' $RTL/present80_$m.v | cat - formal/${m}_props.v > $T/$m.v; echo endmodule >> $T/$m.v
  s=$SECONDS
  yosys -q -l $T/$m.log -p "read_verilog -formal -Itb -Iformal $RTL/present_sbox.v $RTL/present_sbox_inv.v $RTL/present_round.v $T/$m.v;
    hierarchy -top present80_$m; proc; flatten; opt_clean; async2sync; opt; memory_map; opt;
    sat -verify -tempinduct -set-init-zero -prove-asserts -maxsteps 1 present80_$m" > $T/out 2>&1
  if grep -q "Induction step proven: SUCCESS" $T/$m.log; then echo "present80_$m: PROVED for all inputs and all time ($((SECONDS-s)) s)"
  elif grep -q "proof did fail\|SAT proof finished - model found" $T/$m.log; then echo "present80_$m: NOT PROVED"; bad=1
  else echo "present80_$m: ERROR"; tail -5 $T/out; bad=2; fi
done
exit $bad
