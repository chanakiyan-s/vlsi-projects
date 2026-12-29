#!/bin/bash
# RTL against this computer's own processor. Usage: make cpu
cd "$(dirname "$0")/.." || exit 1
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
N=${N:-2000000}; fail=0
build() {  # width mul div skip fuse
    local w=$1; local word=$([ "$w" = 32 ] && echo 0 || echo 1)
    verilator --cc --exe --build -O3 -CFLAGS "-O2 -DWIDTH=$1 -DWORDP=$word" -GXLEN=$1 -GMUL_ARCH=$2 -GDIV_ARCH=$3 \
        -GSKIP=$4 -GFUSE=$5 -GWORD=$word --top-module muldiv_unit --Mdir "$T/o" rtl/*.v "$PWD/tools/check_cpu.cpp" > "$T/log" 2>&1 \
        || { cat "$T/log"; exit 1; }
}
echo "Every operand pair, 8-bit unit with the 4-bit word instructions"
for m in 0 1 2; do for d in 0 1 2; do for s in 0 1; do
    rm -rf "$T/o"; build 8 $m $d $s 1
    printf 'XLEN= 8 MUL_ARCH=%d DIV_ARCH=%d SKIP=%d : ' $m $d $s; "$T/o/Vmuldiv_unit" all || fail=1
done; done; done
echo "Random operands"
for w in 32 64; do for x in "0 0 0" "1 0 1" "1 1 1" "2 2 1" "2 1 0" "0 2 0"; do set -- $x
    rm -rf "$T/o"; build $w $1 $2 $3 1
    printf 'XLEN=%d MUL_ARCH=%d DIV_ARCH=%d SKIP=%d : ' $w $1 $2 $3; "$T/o/Vmuldiv_unit" rand "$N" || fail=1
done; done
[ $fail = 0 ] && echo "ALL EQUAL" || { echo "DIFFERENCES FOUND"; exit 1; }
