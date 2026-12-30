#!/bin/bash
# Line, branch and toggle coverage of the RTL (not of the testbench), W = 32.
# Uniform random runs against the coverage-driven run that stops at 100% functional coverage.
set -e
cd "$(dirname "$0")/.."
D=build/codecov
EXTRA="--coverage -DCODECOV" tools/build.sh $D 32 rtl/alu_pipe.v rtl/alu_shift.v rtl/alu_count.v
one() {   # label, arguments
  l=$1; shift
  ./$D/Vtb_top "$@" +verilator+seed+1 > $D/run.log
  grep -q "RESULT PASS" $D/run.log || { cat $D/run.log; exit 1; }
  python3 - "$l" "$(grep -o 'COVERAGE.*' $D/run.log)" "$(grep -o 'operations=[0-9]*' $D/run.log)" <<'P'
import re, sys
n, open_ = {}, []
for line in open("build/codecov.dat", errors="replace"):
    m = re.match(r"C '(.*)' (\d+)$", line.rstrip("\n"))
    if not m: continue
    f = dict(p.split("\x02", 1) for p in m.group(1).split("\x01") if "\x02" in p)
    if "rtl/" not in f.get("f", ""): continue
    kind = f.get("page", "?").split("/")[0].replace("v_", "")
    hit = int(m.group(2)) > 0
    a = n.setdefault(kind, [0, 0]); a[0] += hit; a[1] += 1
    if not hit: open_.append(f"{f['f'].split('/')[-1]}:{f.get('l')} {kind} {f.get('o', '')}")
assert n, "no RTL coverage points found"
print(f"{sys.argv[1]}, {sys.argv[3]}, functional {sys.argv[2]}")
for k, (h, t) in sorted(n.items()): print(f"    {k:<8} {h:>5} of {t:>5} points  {100*h/t:6.2f}%")
sig = {}
for o in open_:
    where, kind, name = o.split(" ", 2)
    b = re.match(r"(.*)\[(\d+)\]$", name)
    sig.setdefault((where, kind, b.group(1) if b else name), []).append(int(b.group(2)) if b else None)
for (where, kind, name), bits in sig.items():
    if bits == [None]: print(f"    open: {where} {kind} {name}")
    else: print(f"    open: {where} {kind} {name}, {len(bits)} bits between {min(bits)} and {max(bits)}")
P
}
one "uniform random"          +MODE=uniform +N=1000
one "uniform random"          +MODE=uniform +N=7134
one "coverage-driven"         +MODE=feedback +N=3000000 +CLOSE
