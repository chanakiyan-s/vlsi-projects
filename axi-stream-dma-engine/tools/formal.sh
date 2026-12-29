#!/bin/bash
# Proves the properties at the end of rtl/dma_mm2s.v with Yosys and Z3.
# BMC checks the first clocks after power-up, induction extends it to all time,
# and "cover" shows that a completely full buffer can really be reached.
cd "$(dirname "$0")/.." || exit 1
W=$(mktemp -d); trap 'rm -rf "$W"' EXIT
fail=0
prove() {   # data width, burst, log2 of the buffer, open bursts
    yosys -q -p "read_verilog -formal -sv -DFORMAL ${RTL:-rtl}/sync_fifo.v ${RTL:-rtl}/dma_mm2s.v
        chparam -set DATA_W $1 -set MAX_BURST $2 -set FIFO_AW $3 -set MAX_OUT $4 -set LEN_W 14 dma_mm2s
        prep -top dma_mm2s -flatten; memory -nordff -nomap; async2sync; dffunmap; write_smt2 -wires $W/m.smt2" || { fail=1; return; }
    local a b c
    a=$(yosys-smtbmc -s z3 -t 12 "$W/m.smt2" 2>&1 | tail -1 | grep -o "PASSED\|FAILED")
    b=$(yosys-smtbmc -s z3 -i -t 3 "$W/m.smt2" 2>&1 | tail -1 | grep -o "PASSED\|FAILED")
    c=$( [ "$3" -le 3 ] && yosys-smtbmc -s z3 -c -t 24 "$W/m.smt2" 2>&1 | tail -1 | grep -o "PASSED\|FAILED" )
    printf '%3d bit, burst %3d, buffer %3d, %d open: first clocks %s, induction %s, full buffer reached: %s\n' \
        "$1" "$2" $((1 << $3)) "$4" "$a" "$b" "${c:-not run}"
    [ "$a$b" = PASSEDPASSED ] && [ "${c:-PASSED}" = PASSED ] || fail=1
}
prove 32 4 3 2
prove 64 16 6 4
prove 128 32 6 4
prove 32 256 9 3
[ $fail = 0 ] && echo "ALL PROOFS PASSED" || { echo "PROOF FAILED"; exit 1; }
