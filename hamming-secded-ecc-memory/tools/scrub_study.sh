#!/bin/bash
# Effect of the scrub rate on lost words (Verilator, 40 million clocks per line).
cd "$(dirname "$0")/.."; T=$(mktemp -d); trap 'rm -rf $T' EXIT
echo "Scrubbing: 256 words x 39 bits, one random bit flip every 500 clocks on average, 40 million clocks"
for c in "0 1" "6 1" "30 1" "126 1" "0 0"; do set -- $c
  verilator --binary --timing -O3 -Wno-fatal -Wno-lint -Wno-style -Irtl -GGAP=$1 -GEN=$2 --Mdir $T/$1_$2 \
     --top-module scrub_study tools/scrub_study.v rtl/*.v > $T/log 2>&1 || { tail $T/log; exit 1; }
  $T/$1_$2/Vscrub_study | grep lost
done
