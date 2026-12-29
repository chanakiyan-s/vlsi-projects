#!/bin/bash
# Line and toggle coverage of the RTL (not the testbench), all tests, two configurations.
for c in "d16_std 8 16 14 2 0" "d16_fwft 8 16 12 4 1"; do
  set -- $c
  D=build/cc_$1; rm -rf $D; mkdir -p $D
  tools/build.sh $D rtl/sync_fifo.v $2 $3 $4 $5 $6 0 "--coverage -DCODECOV" || exit 1
  for t in smoke fill_drain streaming boundary flush reset random override uniform; do
    ./$D/Vtb_top +TEST=${t}_test +N=20000 +verilator+seed+1 | grep -q PASSED || { echo "FAILED $t"; exit 1; }
    mv build/codecov.dat $D/cov_$t.dat
  done
  verilator_coverage --write $D/all.dat $D/cov_*.dat > /dev/null
  python3 - $D/all.dat $1 <<'P'
import re, sys
n = {}
for line in open(sys.argv[1], errors="replace"):
    m = re.match(r"C '(.*)' (\d+)$", line.rstrip("\n"))
    if not m: continue
    f = dict(p.split("\x02", 1) for p in m.group(1).split("\x01") if "\x02" in p)
    if not f.get("f", "").endswith("sync_fifo.v"): continue
    kind = f.get("page", "?").split("/")[0]
    hit = int(m.group(2)) > 0
    a = n.setdefault(kind, [0, 0]); a[0] += hit; a[1] += 1
    if not hit: print("   not covered:", kind, "line", f.get("l"), f.get("o", ""))
for k, (h, t) in sorted(n.items()): print("%-9s %-10s %d of %d points" % (sys.argv[2], k, h, t))
P
done
