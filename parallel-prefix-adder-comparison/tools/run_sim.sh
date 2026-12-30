#!/bin/bash
# Runs the testbench for many widths and all pipeline depths. Usage: make sim
# Optional: CONFIGS="W:PIPE ..." tools/run_sim.sh
cd "$(dirname "$0")/.." || exit 1
if [ -z "$CONFIGS" ]; then
    for w in 1 2 3 4 5 7 8 13 16 24 32 33 53 64; do for p in 0 1 2 3; do CONFIGS+="$w:$p "; done; done
    CONFIGS+="100:0 100:3 128:1 128:3"
fi
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
one() {     # width, pipeline depth, folder. Wide adders simulate slowly and get fewer random inputs
    n=$(( $1 <= 16 ? 20000 : $1 <= 33 ? 8000 : 4000 ))
    iverilog -g2012 -Wall -Wno-timescale -s tb_adder -Ptb_adder.W=$1 -Ptb_adder.PIPE=$2 -Ptb_adder.NRND=$n -o $3/$1_$2.vvp rtl/*.v tb/tb_adder.v 2> $3/$1_$2.warn &&
    vvp -n $3/$1_$2.vvp | grep -v finish > $3/$1_$2.log || echo "W=$1 PIPE=$2: TEST FAILED (did not run)" > $3/$1_$2.log
}
export -f one
for c in $CONFIGS; do echo "${c/:/ } $T"; done | xargs -P "$(nproc)" -L1 bash -c 'one $0 $1 $2'
for c in $CONFIGS; do cat "$T/${c/:/_}.log"; done | tee "$T/all"
awk '/PASS$/{n++} {for(i=1;i<=NF;i++) if($i ~ /^checks/) c+=$(i-1)} /ERROR|FAILED/{bad=1}
     END{printf "\n%d configurations x 13 adders, %d checks\n%s\n", NR, c, (bad || n != NR) ? "TEST FAILED" : "ALL TESTS PASSED"; exit (bad || n != NR)}' "$T/all"
