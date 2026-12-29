#!/usr/bin/env python3
"""Second opinion on the simulation. Run "make sim" first, then "make crosscheck".
1. Compares all 65,536 results of both cores with the numpy model, bit for bit.
2. Measures the error against numpy's own sine and cosine.
3. Takes the spectrum of the oscillator output and reports its largest spur."""
import sys
import numpy as np
from cordic_model import sincos, error

ok = True
for name in ("pipe", "iter"):
    p, s, c = np.loadtxt(f"sim/{name}.txt", dtype=np.int64, unpack=True)
    ms, mc = sincos(p)
    bad = int(((s != ms) | (c != mc)).sum())
    es, ec = error(p, s, c)
    e = np.concatenate([es, ec])
    print(f"{name}: {len(np.unique(p))} different angles, {bad} mismatches with the Python model, "
          f"worst error {abs(e).max():.3f} LSB, rms {np.sqrt((e ** 2).mean()):.3f}")
    print(f"      sum of all sin {s.sum()}, of all cos {c.sum()}, "
          f"{100 * (np.abs(e) <= 0.5).mean():.1f}% of results are the nearest possible value")
    ok &= bad == 0 and len(np.unique(p)) == 65536

s, c = np.loadtxt("sim/nco.txt", dtype=np.int64, unpack=True)
n = 16384
z = c[:n] + 1j * s[:n]
f = np.abs(np.fft.fft(z)) / n
top = int(f.argmax())
rest = np.delete(f, top)
print(f"oscillator: tone in bin {top} (expected 1021), amplitude {f[top]:.2f} (expected 16384)")
print(f"      largest spur {20 * np.log10(rest.max() / f[top]):.1f} dBc, "
      f"signal to noise {10 * np.log10(f[top] ** 2 / (rest ** 2).sum()):.1f} dB")
ok &= top == 1021

# The tone above uses only phases that 16 bits can hold exactly. Most frequencies
# do not, and cutting the 32-bit phase to 16 bits adds spurs. Python model, because
# 2^20 samples are needed (the model was just shown to equal the RTL).
n = 1 << 20
phase = (np.arange(n, dtype=np.int64) * (65357 << 12)) % (1 << 32)
s, c = sincos(phase >> 16)
f = np.abs(np.fft.fft(c + 1j * s)) / n
top = int(f.argmax())
print(f"tone that needs phase truncation (Python model): largest spur "
      f"{20 * np.log10(np.delete(f, top).max() / f[top]):.1f} dBc, caused by the 16-bit angle")
ok &= top == 65357
print("CROSSCHECK PASSED" if ok else "CROSSCHECK FAILED")
sys.exit(not ok)
