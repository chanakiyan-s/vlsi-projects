#!/bin/bash
# RTL against a RISC-V emulator that executes the real instructions. Usage: make qemu
cd "$(dirname "$0")/.." || exit 1
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
N=${N:-1000000}; fail=0
for w in 32 64; do
    python3 tools/qemu_vectors.py $w $N "$T/v$w" || exit 1
    word=$([ $w = 64 ] && echo 1 || echo 0)
    for x in "0 0 0" "1 0 1" "1 1 1" "2 2 1"; do set -- $x; rm -rf "$T/o"
        verilator --cc --exe --build -O3 -CFLAGS "-O2 -DWIDTH=$w -DWORDP=$word" -GXLEN=$w -GWORD=$word -GMUL_ARCH=$1 \
            -GDIV_ARCH=$2 -GSKIP=$3 --top-module muldiv_unit --Mdir "$T/o" rtl/*.v "$PWD/tools/check_cpu.cpp" > "$T/log" 2>&1 \
            || { cat "$T/log"; exit 1; }
        printf 'XLEN=%d MUL_ARCH=%d DIV_ARCH=%d SKIP=%d : ' $w $1 $2 $3; "$T/o/Vmuldiv_unit" file "$T/v$w" || fail=1
    done
done
[ $fail = 0 ] && echo "ALL EQUAL" || { echo "DIFFERENCES FOUND"; exit 1; }
