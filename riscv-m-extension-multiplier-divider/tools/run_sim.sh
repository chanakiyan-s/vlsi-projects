#!/bin/bash
# Simulates all 144 configurations with Icarus Verilog, shared between the processor cores.
cd "$(dirname "$0")/.." || exit 1
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
J=${JOBS:-$(nproc)}; STEP=6
one() {
    iverilog -g2012 -Wall -Wno-timescale -s tb_muldiv -Ptb_muldiv.FIRST=$1 -Ptb_muldiv.LAST=$(($1 + STEP - 1)) \
        -o "$T/$1.vvp" rtl/*.v tb/muldiv_env.v tb/tb_muldiv.v && vvp "$T/$1.vvp" > "$T/$1.log" || echo "RUN FAILED" >> "$T/$1.log"
}
export -f one; export T STEP
seq 0 $STEP 143 | xargs -P "$J" -I{} bash -c 'one {}'
for f in $(seq 0 $STEP 143); do cat "$T/$f.log"; done > "$T/all"
grep -E "ERROR|FAILED" "$T/all" | head -20
grep "^XLEN" "$T/all"
echo "----------------------------------------------------------------"
awk '/^XLEN/ {n++; for (i = 1; i <= NF; i++) { if ($i == "operations") o += $(i-1); if ($i == "checks") c += $(i-1); if ($i == "errors") e += $(i-1) }}
     END { printf "%d configurations, %d operations, %d checks, %d errors\n", n, o, c, e; exit !(n == 144 && e == 0) }' "$T/all" \
  && [ "$(grep -c 'TEST PASSED' "$T/all")" = 24 ] && echo "TEST PASSED" || { echo "TEST FAILED"; exit 1; }
