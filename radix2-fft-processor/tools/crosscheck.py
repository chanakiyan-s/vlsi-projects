#!/usr/bin/env python3
"""Compare RTL simulation results with numpy.

1. bit for bit with tools/fft_model.py
2. with numpy.fft (double precision), for bins without clamping
"""
import os
import subprocess
import sys
import numpy as np
from fft_model import Model

CFG = [  # LOGN W TW RND MUL3 FRAMES
    (3, 12, 12, 2, 0, 1500), (4, 16, 16, 2, 1, 1000), (6, 16, 16, 2, 0, 300),
    (6, 16, 16, 0, 0, 300), (8, 16, 16, 2, 0, 100), (8, 24, 24, 1, 0, 100),
    (10, 16, 18, 2, 1, 25)]
bad = total = bins = 0
print("arch    N  W TW rnd  frames  words    model diff   bins vs numpy.fft  max error (LSB)")
for (n, w, tw, rnd, m3, fr) in CFG:
    for arch in (0, 1, 2):
        N = 1 << n
        par = dict(LOGN=n, W=w, TW=tw, RND=rnd, MUL3=m3, ARCH=arch, FRAMES=fr, SEED=77 + n)
        src = ["rtl/" + f for f in sorted(os.listdir("rtl"))] + ["tb/tb_fft.sv"]
        subprocess.check_call(["iverilog", "-g2012", "-o", "sim/x.vvp"]
                              + [f"-Ptb_fft.{k}={v}" for k, v in par.items()] + src)
        # The reset test discards frames, which would break the pairing of the two
        # files, so only frames whose results arrive before it are used.
        log = subprocess.check_output(["vvp", "-n", "sim/x.vvp", "+dump"], text=True)
        if ", 0 errors" not in log:
            sys.exit("simulation failed\n" + log)
        cfgs, xs = [], []
        with open("sim/frames_in.txt") as f:
            for line in f:
                if line[0] == "F":
                    cfgs.append(tuple(map(int, line.split()[1:])))
                else:
                    xs.append(tuple(map(int, line.split())))
        ys = np.loadtxt("sim/frames_out.txt", dtype=np.int64)
        nf = len(cfgs) - 6 - 12 * 4                # T7 sends 6 frames, T6 12 x (3+1)
        x = np.array(xs, dtype=np.int64)[:nf * N].reshape(nf, N, 2)
        y = ys[:nf * N].reshape(nf, N, 4)
        mod, diff, worst, cnt = Model(w, tw, rnd), 0, 0.0, 0
        for i in range(nf):
            inv, sch = cfgs[i]
            o = y[i][np.argsort(y[i][:, 0])]
            r, im, ov = mod.fft(x[i, :, 0], x[i, :, 1], sch, inv)
            diff += int(np.sum((o[:, 1] != r[0]) | (o[:, 2] != im[0]) | (o[:, 3] != ov[0])))
            c = x[i, :, 0] + 1j * x[i, :, 1]
            ref = (np.fft.ifft(c) * N if inv else np.fft.fft(c)) / 2 ** bin(sch).count("1")
            ok = o[:, 3] == 0
            if ok.any():
                # stages without halving let earlier errors grow, so scale is per frame
                e = np.abs(o[:, 1] + 1j * o[:, 2] - ref)[ok].max()
                if sch == N - 1:
                    worst = max(worst, e)
                # generous bound: every stage adds < 1.5 LSB + twiddle error, then grows by <= 2
                bound = N * (1.5 * n + 3 * 2.0 ** (w - tw) * n)
                if e > bound:
                    diff += 1
                cnt += int(ok.sum())
        bad += diff
        total += nf * N
        bins += cnt
        print(f"  {arch}  {N:5d} {w:2d} {tw:2d}  {rnd}  {nf:6d} {nf*N:7d}  {diff:6d}       {cnt:9d}          {worst:6.2f} (DFT/N)")
os.remove("sim/x.vvp")
os.remove("sim/frames_in.txt")
os.remove("sim/frames_out.txt")
print(f"TOTAL: {total} output words equal to the Python model, {bins} compared with numpy.fft, {bad} differences")
print("CROSSCHECK PASSED" if bad == 0 else "CROSSCHECK FAILED")
sys.exit(bad != 0)
