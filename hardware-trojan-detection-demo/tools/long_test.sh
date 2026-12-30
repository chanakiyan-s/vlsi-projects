#!/bin/bash
# Long random test of the clean and the five infected cores with Verilator.
# Usage: long_test.sh [blocks]
N=${1:-1000000}; D=$(mktemp -d); trap 'rm -rf $D' EXIT
echo "random blocks per core: $N (time bomb set to 2^20 = 1048576 blocks)"
for t in 0 1 2 3 4 5; do
  verilator --cc --exe --build -O3 -CFLAGS "-O2" -Wno-fatal -Wno-WIDTH -GTROJAN=$t --top-module present80_infected --Mdir $D/$t \
    rtl/present_round.v rtl/present_sbox.v infected/present80_infected.v $PWD/tb/long_test.cpp -o long_test > $D/log 2>&1 || { cat $D/log; exit 1; }
  echo "trojan $t: $($D/$t/long_test $N)"
done
