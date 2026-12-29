"""Shared helpers: quantised layer description, integer model, and running the RTL."""
import math
import os
import subprocess
import numpy as np

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


class Layer:
    """w: [cout, cin, 3, 3] int8 (depthwise: [cout, 1, 3, 3]); images are [h, w, c]."""

    def __init__(self, w, bias, mult, shift, zi, zo, amin, amax, pad=0, stride2=0, dw=0, pool=0):
        self.w, self.bias, self.mult, self.shift = [np.asarray(a, dtype=np.int64) for a in (w, bias, mult, shift)]
        self.zi, self.zo, self.amin, self.amax = zi, zo, amin, amax
        self.pad, self.stride2, self.dw, self.pool = pad, stride2, dw, pool


def job(layer, images, gaps=0):
    L = layer
    h, w, ci = images[0].shape
    co = len(L.bias)
    out = [f"{w} {h} {ci} {co} {L.pad} {L.stride2} {L.dw} {L.pool} "
           f"{L.zi} {L.zo} {L.amin} {L.amax} {len(images)} {gaps}"]
    kernels = L.w[:, 0] if L.dw else L.w.reshape(-1, 3, 3)
    for k in kernels:
        out.append("".join(f"{int(v) & 255:02x}" for v in reversed(k.reshape(-1))))
    for b, m, s in zip(L.bias, L.mult, L.shift):
        out.append(f"{(int(s) << 48) | (int(m) << 32) | (int(b) & 0xffffffff):x}")
    for im in images:
        out.append(" ".join(map(str, im.reshape(-1))))
    return "\n".join(out)


def build(po=4):
    exe = f"{ROOT}/obj_dir/files{po}/Vtb_files"
    os.makedirs(f"{ROOT}/obj_dir", exist_ok=True)
    rtl = sorted(f"rtl/{f}" for f in os.listdir(f"{ROOT}/rtl"))
    subprocess.run(["verilator", "--binary", "--timing", "-j", "2", "-O3", f"-DPO={po}", "-Wno-fatal", "-Wno-lint",
                    "-Wno-style", "-Wno-TIMESCALEMOD", "--top-module", "tb_files", "--Mdir", f"obj_dir/files{po}",
                    *rtl, "tb/tb_files.v"], cwd=ROOT, check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    return exe


def run(exe, jobs):
    """Returns one (values, cycles) pair per image."""
    with open(f"{ROOT}/obj_dir/jobs.txt", "w") as f:
        f.write("\n".join(jobs) + "\n")
    subprocess.run([exe], cwd=ROOT, check=True, stdout=subprocess.DEVNULL)
    res, cur = [], []
    for line in open(f"{ROOT}/obj_dir/out.txt"):
        if line[0] == "e":
            raise RuntimeError("the engine reported an error")
        if line[0] == "c":
            res.append((np.array(cur, dtype=np.int64), int(line.split()[1])))
            cur = []
        else:
            cur.append(int(line))
    return res


def quantise_scale(s):
    """s = mult / 2^shift with a 16-bit mult."""
    m, e = math.frexp(s)
    mult, shift = round(m * 65536), 16 - e
    if mult == 65536:
        mult, shift = 32768, shift - 1
    assert 0 <= shift <= 63
    return mult, shift
