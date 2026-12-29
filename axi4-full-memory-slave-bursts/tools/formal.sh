#!/bin/bash
# Proofs with Yosys and Z3 (pip install z3-solver). BMC checks the first clocks after
# reset, induction extends it to all time, cover shows that the hard case can be reached.
cd "$(dirname "$0")/.." || exit 1
R=${RTL:-rtl}
W=$(mktemp -d); trap 'rm -rf "$W"' EXIT
fail=0
res() { grep -o "PASSED\|FAILED" <<< "$(tail -1)"; }
prove() {   # name | top | files | chparam | clocks | induction (0: one step proves all)
    yosys -q -p "read_verilog -formal -sv -DFORMAL $3; ${4:+chparam $4 $2;} prep -top $2 -flatten; memory -nordff -nomap
        async2sync; dffunmap; write_smt2 -wires $W/m.smt2" > "$W/log" 2>&1 || { echo "$1: build failed"; tail -3 "$W/log"; fail=1; return; }
    local a b=- c
    a=$(yosys-smtbmc -s z3 -t "$5" "$W/m.smt2" 2>&1 | res)
    [ "$6" = 0 ] || b=$(yosys-smtbmc -s z3 -i -t "$6" "$W/m.smt2" 2>&1 | res)
    c=$(yosys-smtbmc -s z3 -c -t 20 "$W/m.smt2" 2>&1 | res)
    printf '%-46s first clocks %s, induction %s, cover %s\n' "$1" "$a" "$b" "$c"
    [ "$a" = PASSED ] && [ "$b" != FAILED ] && [ -n "$b" ] && [ "$c" = PASSED ] || fail=1
}
B="$R/axi_burst_next.v $R/axi_burst_check.v tb/formal/burst_proof.v"
prove "burst addresses and rules, 64 bit, 16 KB"  burst_proof "$B" "" 1 0
prove "burst addresses and rules, 8 bit, 4 KB"    burst_proof "$B" "-set MEM_AW 12 -set SIZE_M 0" 1 0
prove "burst addresses and rules, 1024 bit, 1 MB" burst_proof "$B" "-set MEM_AW 20 -set SIZE_M 7" 1 0
M="$R/axi_excl_monitor.v"
prove "exclusive monitor, 1 reservation"          axi_excl_monitor "$M" "-set ID_W 3 -set MEM_AW 12 -set EX_N 1" 8 3
prove "exclusive monitor, 2 reservations"         axi_excl_monitor "$M" "-set ID_W 3 -set MEM_AW 12 -set EX_N 2" 8 3
prove "exclusive monitor, 4 reservations"         axi_excl_monitor "$M" "-set ID_W 3 -set MEM_AW 12 -set EX_N 4 -set SIZE_M 5" 8 3
C="$R/sync_fifo.v $R/axi_burst_next.v $R/axi_burst_check.v"
prove "read channel, latency 1"                   axi_rd_ch "$C $R/axi_rd_ch.v" "-set DATA_W 8 -set SIZE_M 0 -set MEM_AW 12 -set ADDR_W 13 -set ID_W 1" 12 2
prove "read channel, latency 2"                   axi_rd_ch "$C $R/axi_rd_ch.v" "-set DATA_W 8 -set SIZE_M 0 -set MEM_AW 12 -set ADDR_W 13 -set ID_W 1 -set OUT_REG 1" 12 2
prove "write channel"                             axi_wr_ch "$C $R/axi_wr_ch.v" "-set DATA_W 8 -set SIZE_M 0 -set MEM_AW 12 -set ADDR_W 13 -set ID_W 1" 12 2
[ $fail = 0 ] && echo "ALL PROOFS PASSED" || { echo "PROOF FAILED"; exit 1; }
