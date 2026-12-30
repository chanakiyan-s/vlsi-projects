#!/bin/bash
# The library must be clean, and every design in tb/naive_cdc.v must be flagged.
set -e
C="python3 tools/cdc_check.py --clock s_clk --clock d_clk"
$C --top cdc_lib_top --gray u_fifo2.wg --gray u_fifo2.rg --gray u_gray.g --gray u_event.sg --gray u_event.dg rtl/*.v
echo
for x in naive_bus:BUS naive_pulse:none naive_glitch:LOGIC naive_onehot:RELATED naive_direct:NOSYNC naive_twice:TWICE; do
  t=${x%:*}; e=${x#*:}
  if [ $e = none ]; then $C --top $t rtl/*.v tb/naive_cdc.v; else $C --top $t --expect $e rtl/*.v tb/naive_cdc.v; fi
done
echo
echo "naive_pulse is wrong too, but its structure is fine. Only simulation finds a pulse that is too short."
