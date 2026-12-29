#!/bin/bash
# run.sh <testbench> [iverilog flags]: compile and run one testbench
t=$1; shift
mkdir -p sim; o=$(mktemp -u sim/$t.XXXXXX.vvp)
iverilog -g2012 -Wall -Wno-timescale -Itb "$@" -s $t -o $o rtl/*.v tb/gmii_monitor.v tb/$t.v 2>&1 | grep -v -E 'sorry|sensitive to all'
stdbuf -oL vvp -n $o $PLUS | grep --line-buffered -v '\$finish called'
rm -f $o
