#!/bin/sh
# Runs the testbench in several configurations. GA and GB are decimal here.
run() {
    out=$(mktemp)
    iverilog -g2012 -Wall -Wno-timescale $(for p in "$@"; do echo "-Ptb_viterbi.$p"; done) \
        -o "$out" rtl/*.v tb/ref_decoder.v tb/tb_viterbi.v && vvp "$out" | grep -E "ERROR|^frames|RESULT"
    rm -f "$out"
}
run SEED=2                                          # K=7, 3-bit soft, traceback
run SEED=3 TRACE=0                                  # register exchange
run SEED=4 BEST=0                                   # trace from state 0
run SEED=5 SW=1                                     # hard decision
run SEED=6 SW=4 D=96                                # 4-bit soft, deeper
run SEED=7 D=7                                      # smallest useful depth
run SEED=8 TRACE=0 D=8 BEST=0                       # smallest, register exchange
run SEED=9 K=3 GA=7 GB=5 D=16                       # 4 states
run SEED=10 K=5 GA=19 GB=29 D=30 TRACE=0            # 16 states, depth not 2^n
run SEED=11 K=9 GA=491 GB=369 D=56 SCALE=30         # 256 states
