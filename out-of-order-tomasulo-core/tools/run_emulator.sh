#!/bin/bash
# Random programs: result of the core against the emulator Unicorn (QEMU).
cd "$(dirname "$0")/.." || exit 1
N=${1:-1000}; W=$(mktemp -d); trap 'rm -rf "$W"' EXIT
python3 tools/emu_programs.py "$N" "$W" || exit 1
verilator --binary --timing -j 0 -O3 -Wno-fatal -Wno-lint -Wno-style -Irtl -Itb --top-module tb_ooo_core \
    --Mdir "$W/x" rtl/*.v tb/*.v -o t > "$W/log" 2>&1 || { echo "BUILD FAILED"; exit 1; }
n=0; bad=0; ins=0
while read -r e; do
    o=$("$W/x/t" +hex="$W/p$n.hex" +lat=$((n % 12 + 1)))
    read -r _ got _ i _ <<<"$(grep RESULT <<<"$o")"
    if [ "$got" != "$e" ] || ! grep -q "TEST PASSED" <<<"$o"; then bad=$((bad + 1)); echo "program $n: got $got, emulator $e"; fi
    ins=$((ins + i)); n=$((n + 1))
done < "$W/expect.txt"
echo "$n random programs, $ins instructions, $bad results differ from the emulator"
[ $bad = 0 ] && [ $n -gt 0 ] && echo "TEST PASSED" || echo "TEST FAILED"
