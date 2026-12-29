#!/usr/bin/env python3
"""Generic cell counts (Yosys) of one PE, the whole array and one lane."""
import glob
import json
import os
import subprocess

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.makedirs(f"{ROOT}/obj_dir", exist_ok=True)
SRC = " ".join(f for f in sorted(glob.glob(f"{ROOT}/rtl/*.v")) if "ram_1r1w" not in f)


def cells(top, **par):
    out = f"{ROOT}/obj_dir/stat.json"
    sets = " ".join(f"-set {k} {v}" for k, v in par.items())
    subprocess.run(["yosys", "-q", "-p", f"read_verilog -lib {ROOT}/rtl/ram_1r1w.v; read_verilog -sv {SRC}; "
                    f"chparam {sets} {top}; synth -flatten -top {top}; tee -q -o {out} stat -json"], check=True, stderr=subprocess.DEVNULL)
    c = json.load(open(out))["design"]["num_cells_by_type"]
    ff = sum(v for k, v in c.items() if "DFF" in k)
    return sum(c.values()) - ff, ff


for n, rw in ((4, 2), (8, 3), (16, 4)):
    for fast in (0, 1):
        logic, ff = cells("ws_array", N=n, FAST=fast, RW=rw, SW=16 + rw)
        print(f"{n:2d} x {n:<2d} array, {'tagged' if fast else 'shift '} loading: {logic:6d} gates, {ff:6d} flip-flops")
logic, ff = cells("lane")
print(f"one lane (bias, scaling, control, without its two memories): {logic} gates, {ff} flip-flops")
