#!/usr/bin/env python3
"""Proves round_clamp against formal/round_clamp_spec.v with the SAT solver in Yosys: all 2^48 products and
all zero points and limits, one proof per shift value. The two pipeline registers are turned into wires,
because only the arithmetic is compared."""
import os
import re
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
rtl = open(f"{ROOT}/rtl/round_clamp.v").read()
if "--bug" in sys.argv:                 # the proof must fail for a wrong design
    assert "(sticky || flr[0])" in rtl
    rtl = rtl.replace("(sticky || flr[0])", "(sticky || !flr[0])")
os.makedirs(f"{ROOT}/obj_dir", exist_ok=True)
comb = f"{ROOT}/obj_dir/round_clamp_comb.v"
text, n = re.subn(r"always @\(posedge clk\)", "always @*", rtl)
assert n == 2
open(comb, "w").write(text.replace("<= !big ?", "= !big ?").replace("up <=", "up =").replace("out <=", "out ="))


def prove(s):
    cmd = (f"read_verilog -sv {comb} {ROOT}/formal/round_clamp_spec.v; prep -flatten -top miter; "
           f"connect -set shift 6'd{s}; opt -full; techmap; opt -full; sat -prove same 1 -verify miter")
    p = subprocess.run(["yosys", "-q", "-p", cmd], capture_output=True, text=True)
    return p.returncode == 0


with ThreadPoolExecutor(os.cpu_count()) as ex:
    ok = list(ex.map(prove, range(64)))
print(f"round_clamp equals its definition for {sum(ok)} of 64 shift values (all products, zero points and limits)")
if not all(ok):
    print("not proved for shift", [s for s in range(64) if not ok[s]])
raise SystemExit(not all(ok))
