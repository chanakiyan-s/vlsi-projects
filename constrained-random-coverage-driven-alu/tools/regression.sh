#!/bin/bash
# Full regression: model check, exhaustive run at W = 8, random runs in 4 widths and 3 modes.
set -e
cd "$(dirname "$0")/.."
seeds=${SEEDS:-10}
echo "== Reference model against the real processor"
g++ -O2 -Wall -o build/model_check tools/model_check.cpp
./build/model_check 1000000
echo
echo "== Every operand pair, every operation code, both carry values, W = 8"
./build/w8/Vtb_top +MODE=exhaustive | grep -E "RESULT|ERROR"
echo
echo "== Example of a coverage report: W = 32, feedback mode, seed 1"
./build/w32/Vtb_top +MODE=feedback +N=2000000 +CLOSE +verilator+seed+1 | grep -v finish
echo
echo "== Runs until coverage is 100% (constrained, feedback) and a fixed length (uniform), $seeds seeds each"
for w in 8 16 32 64; do for m in uniform constrained feedback; do
  if [ $m = uniform ]; then args="+N=200000"; else args="+N=3000000 +CLOSE"; fi
  for s in $(seq 1 $seeds); do
    ./build/w$w/Vtb_top +MODE=$m $args +verilator+seed+$s | grep -E "RESULT|COVERAGE|CLOSED|ERROR" | sed "s/^RESULT/seed=$s RESULT/"
  done > build/reg.txt
  cat build/reg.txt >> build/reg_all.$$
  python3 - $w $m <<'P'
import re, statistics, sys
t = open("build/reg.txt").read()
res = re.findall(r"RESULT (\w+) .*operations=(\d+) clocks=(\d+) resets=(\d+) checks=(\d+) errors=(\d+)", t)
cov = [float(x) for x in re.findall(r"= ([\d.]+)%", t)]
cl = [x for x in re.findall(r"CLOSED_AT (\w+)", t)]
ops = sum(int(r[1]) for r in res)
line = f"W={sys.argv[1]:<3} {sys.argv[2]:<12} {sum(r[0]=='PASS' for r in res)}/{len(res)} passed  {ops:>9} operations  {sum(int(r[4]) for r in res):>9} checks  lowest coverage {min(cov):6.2f}%"
if all(c != "never" for c in cl):
    v = sorted(map(int, cl)); line += f"  closed after {v[0]} to {v[-1]}, median {int(statistics.median(v))}"
print(line)
if any(r[0] != 'PASS' for r in res) or not res: print(t); sys.exit(1)
P
done; done
echo
./build/w8/Vtb_top +MODE=exhaustive | grep RESULT >> build/reg_all.$$
python3 - build/reg_all.$$ <<'P'
import re, sys
res = re.findall(r"RESULT (\w+) .*operations=(\d+) clocks=(\d+) resets=(\d+) checks=(\d+) errors=(\d+)", open(sys.argv[1]).read())
bad = [r for r in res if r[0] != "PASS"]
print(f"TOTAL {len(res)} runs, {len(res)-len(bad)} passed, {sum(int(r[1]) for r in res):,} operations, "
      f"{sum(int(r[3]) for r in res):,} resets, {sum(int(r[4]) for r in res):,} checks, {sum(int(r[5]) for r in res)} errors")
print("ALL TESTS PASSED" if not bad else "FAILED"); sys.exit(1 if bad else 0)
P
rm -f build/reg_all.$$ build/reg.txt
