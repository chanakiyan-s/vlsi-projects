#!/bin/bash
# The long test: each configuration is compiled with Verilator (version 5) and
# run with many more messages, including one of a million bytes.
# Usage: make long
cd "$(dirname "$0")/.." || exit 1
mkdir -p sim; rm -f sim/vec_*.txt
D=sim/obj_dir
for n in $(seq 0 11); do
    rm -rf $D
    verilator --binary --timing -j 2 -Wno-fatal -Wno-lint -Wno-style --top-module tb_sha256 \
        -GCONFIGS=$((1 << n)) -GN_RANDOM=3000 -GN_CHAIN=1000 -GMAX_LEN=1100 -GMILLION=1 \
        --Mdir $D -o long tb/*.v rtl/*.v > sim/build.txt 2>&1 || { echo "BUILD FAILED"; tail -5 sim/build.txt; exit 1; }
    $D/long +vec > sim/one.log
    grep -E "ERROR|bytes in" sim/one.log
    line=$(grep -A1 "^UNROLL" sim/one.log)
    [ $n = 0 ] && head -1 <<<"$line"
    tail -1 <<<"$line"
    grep -q "ALL TESTS PASSED" sim/one.log || { echo "TEST FAILED"; exit 1; }
done > >(tee sim/long.tmp)
[ "${PIPESTATUS[0]}" = 0 ] || exit 1
wait
awk '/^ *[124] +[01] +[01] /{m += $4; c += $5; e += $6; n++}
     END {printf "TOTAL: %d messages, %d checks, %d errors in %d configurations\n", m, c, e, n
          print (n == 12 && e == 0) ? "ALL TESTS PASSED" : "TEST FAILED"}' sim/long.tmp
rm -rf $D sim/one.log sim/long.tmp sim/build.txt
