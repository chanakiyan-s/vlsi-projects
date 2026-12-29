#!/bin/bash
# Runs the testbench on every configuration. Used by "make sim".
set -e -o pipefail
SRC=${1:-.}
OUT=$(mktemp -d); trap 'rm -rf "$OUT"' EXIT
# LOGN W TW RND MUL3 FRAMES
CONFIGS="2 8 8 2 0 400
2 12 10 0 1 400
3 16 16 1 0 400
4 16 16 2 0 400
4 8 12 1 1 400
5 10 18 0 0 300
6 16 16 2 1 200
6 24 24 2 0 200
8 16 16 2 0 80
8 12 14 1 1 80
10 16 18 2 0 25"
score() { # adds the RESULT line of $OUT/log
  local res c e
  res=$(grep '^RESULT' "$OUT/log") || { echo "no result"; fails=$((fails+1)); return; }
  c=$(sed -E 's/.*: ([0-9]+) checks, ([0-9]+) errors/\1/' <<<"$res")
  e=$(sed -E 's/.*: ([0-9]+) checks, ([0-9]+) errors/\2/' <<<"$res")
  total=$((total+c)); fails=$((fails+e)); runs=$((runs+1))
}
fails=0; total=0; runs=0
iverilog -g2012 -Wall -Wno-timescale -o "$OUT/t.vvp" "$SRC"/rtl/round_sat.v "$SRC"/tb/tb_round_sat.sv
vvp -n "$OUT/t.vvp" | grep -v finish | tee "$OUT/log"; score
while read -r n w tw r m f; do
  for a in 0 1 2; do
    iverilog -g2012 -Wall -Wno-timescale -Ptb_fft.LOGN=$n -Ptb_fft.W=$w -Ptb_fft.TW=$tw \
      -Ptb_fft.RND=$r -Ptb_fft.MUL3=$m -Ptb_fft.ARCH=$a -Ptb_fft.FRAMES=$f -Ptb_fft.SEED=$((n*100+a+1)) \
      -o "$OUT/t.vvp" "$SRC"/rtl/*.v "$SRC"/tb/tb_fft.sv
    vvp -n "$OUT/t.vvp" | grep -v finish | tee "$OUT/log"; score
  done
done <<<"$CONFIGS"
echo "TOTAL: $runs runs, $total checks, $fails errors"
if [ $fails -eq 0 ] && [ $runs -eq 34 ]; then echo "ALL TESTS PASSED"; else echo "TESTS FAILED"; exit 1; fi
