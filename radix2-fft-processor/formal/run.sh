#!/bin/bash
# Proofs with the SAT solver inside Yosys. No bound on time where "induction".
cd "$(dirname "$0")/.."
bad=0
prove() { # name, yosys script
  if yosys -q -p "$2" >/tmp/fft_formal.$$ 2>&1; then echo "PROVED  $1"; else echo "FAILED  $1"; tail -3 /tmp/fft_formal.$$; bad=1; fi
  rm -f /tmp/fft_formal.$$
}
PREP="prep -flatten; memory_map; async2sync; opt -full"
IND="sat -verify -tempinduct -prove-asserts -set-init-zero -set-assumes -maxsteps 6"
for lg in 0 1 2 3 4 5 6; do
  prove "delay memory of the L=$((1<<lg)) stage: no port conflict, no word lost (induction)" \
    "read_verilog -formal rtl/sdf_stage.v rtl/round_sat.v rtl/cmul.v rtl/twiddle_rom.v; chparam -set LG $lg -set W 3 -set TW 4 sdf_stage; hierarchy -top sdf_stage; $PREP; $IND"
done
for n in 2 3 4 6 8 10; do
  prove "reorder buffer N=$((1<<n)): one buffer is enough (induction)" \
    "read_verilog -formal rtl/bitrev_buffer.v; chparam -set LOGN $n -set DW 1 bitrev_buffer; prep -top bitrev_buffer; delete t:\$mem*; async2sync; opt -full; $IND"
done
for w in 3 4; do
  prove "3 and 4 multiplier products are equal for all inputs, $w x $w bits (4 clocks from reset)" \
    "read_verilog -formal formal/cmul_miter.v rtl/cmul.v; chparam -set AW $w -set BW $w cmul_miter; hierarchy -top cmul_miter; $PREP; sat -verify -tempinduct -prove-asserts -set-init-zero -maxsteps 6"
done
[ $bad -eq 0 ] && echo "ALL PROOFS DONE"
exit $bad
