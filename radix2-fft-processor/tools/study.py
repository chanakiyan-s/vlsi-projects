#!/usr/bin/env python3
"""Accuracy study with the bit-exact model (tools/fft_model.py, checked against
the RTL by crosscheck.py). Writes docs/accuracy.png."""
import sys
import numpy as np
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from fft_model import Model

rng = np.random.default_rng(1)
MODES = ["truncate", "half up", "half to even"]


def disc(frames, n, r):
    """Random complex samples inside a circle of radius r"""
    a, m = rng.uniform(0, 2 * np.pi, (frames, n)), r * np.sqrt(rng.uniform(0, 1, (frames, n)))
    return np.rint(m * np.cos(a)).astype(np.int64), np.rint(m * np.sin(a)).astype(np.int64)


def snr(w, tw, rnd, n, sched, r, frames=40):
    x, y = disc(frames, 1 << n, r)
    re, im, ov = Model(w, tw, rnd).fft(x, y, sched)
    ref = np.fft.fft(x + 1j * y) / 2 ** bin(sched).count("1")
    err = re + 1j * im - ref
    return 10 * np.log10(np.mean(abs(ref) ** 2) / np.mean(abs(err) ** 2)), err.mean(), ov.any(axis=1).mean()


print("1. Signal-to-noise ratio in dB, white full-scale input, output = DFT/N, W = TW = 16")
print("       N " + "".join(f"{m:>14s}" for m in MODES))
curves = np.zeros((3, 9))
for n in range(2, 11):
    row = [snr(16, 16, r, n, 2 ** n - 1, 32000)[0] for r in range(3)]
    curves[:, n - 2] = row
    print(f"  {1 << n:6d} " + "".join(f"{v:14.1f}" for v in row))

print("\n2. Mean error in LSB (real part, over all bins), N = 256, output = DFT/N")
for r in range(3):
    _, m, _ = snr(16, 16, r, 8, 255, 32000, 400)
    print(f"  {MODES[r]:14s} {m.real:8.4f}")

print("\n3. Where to halve: N = 256, W = TW = 16, white input, half to even")
print("   stages halved        input radius   SNR dB   frames with clamping")
for name, sch, r in (("all 8 (DFT/256)", 0xFF, 2000), ("0-3 (DFT/16)", 0x0F, 2000), ("0, 2, 4, 6 (DFT/16)", 0x55, 2000),
                     ("1, 3, 5, 7 (DFT/16)", 0xAA, 2000), ("4-7 (DFT/16)", 0xF0, 2000), ("4-7 (DFT/16)", 0xF0, 4000),
                     ("none (DFT)", 0x00, 500), ("none (DFT)", 0x00, 2000)):
    s, _, o = snr(16, 16, 2, 8, sch, r, 200)
    print(f"   {name:22s} {r:8d}   {s:8.1f}   {100*o:8.1f}%")

print("\n4. Is halving every stage always safe? N = 256, W = 16, 2000 frames each")
m = Model(16, 16, 2)
for name, (x, y) in (("|re|, |im| up to full scale (square)", tuple(rng.choice([-32768, 32767], (2, 2000, 256)))),
                     ("|x| <= 32767 (circle), on the edge", (lambda a: (np.trunc(32767 * np.cos(a)).astype(np.int64),
                      np.trunc(32767 * np.sin(a)).astype(np.int64)))(rng.uniform(0, 2 * np.pi, (2000, 256))))):
    _, _, ov = m.fft(x, y, 255)
    print(f"   {name:38s} frames with clamping: {ov.any(axis=1).sum()}")

print("\n5. Twiddle width, N = 1024, W = 16, DFT/N, half to even")
for tw in (8, 10, 12, 14, 16, 18, 20):
    print(f"   TW = {tw:2d}   {snr(16, tw, 2, 10, 1023, 32000)[0]:6.1f} dB")

# ---------------------------------------------------------------- figure
fig, ax = plt.subplots(1, 2, figsize=(12.5, 4.6))
col, mk = ["#c1440e", "#7a7a7a", "#1f5fa8"], ["s", "^", "o"]
xs = [1 << n for n in range(2, 11)]
for r in range(3):
    ax[0].plot(xs, curves[r], color=col[r], marker=mk[r], ms=5, lw=1.8, ls="--" if r == 1 else "-", label=MODES[r])
ax[0].set_xscale("log", base=2)
ax[0].set_xticks(xs, [str(v) for v in xs])
ax[0].set_xlabel("N")
ax[0].set_ylabel("signal-to-noise ratio (dB)")
ax[0].set_title("White input, 16-bit data, output = DFT/N", fontsize=11, loc="left")
ax[0].legend(frameon=False, title="rounding")
n = 1024
t = np.arange(n)
sig = 16000 * np.exp(2j * np.pi * 100 * t / n) + 16 * np.exp(2j * np.pi * 300 * t / n) \
    + rng.normal(0, 0.5, n) + 1j * rng.normal(0, 0.5, n)
x, y = np.rint(sig.real).astype(np.int64), np.rint(sig.imag).astype(np.int64)
re, im, ov = Model(16, 18, 2).fft(x, y, 1023)
db = lambda v: 20 * np.log10(np.maximum(abs(v), 0.5) / 16000)
ax[1].plot(t, db(re[0] + 1j * im[0]), color=col[2], lw=0.9)
ax[1].annotate("bin 100", (100, 0), (125, -4), fontsize=9)
ax[1].annotate("bin 300, 60 dB lower", (300, -60), (325, -58), fontsize=9)
ax[1].set_xlabel("bin")
ax[1].set_ylabel("level (dB)")
ax[1].set_xlim(0, n - 1)
ax[1].set_ylim(-95, 8)
ax[1].set_title("Two tones, N = 1024, output = DFT/N (zeros drawn at -90 dB)", fontsize=11, loc="left")
print("\n6. Two-tone figure: clamped bins", int(ov.sum()), " levels", np.round(db(re[0] + 1j * im[0])[[100, 300]], 2))
for a in ax:
    a.grid(alpha=0.25)
    for s in ("top", "right"):
        a.spines[s].set_visible(False)
plt.tight_layout()
plt.savefig(sys.argv[1], dpi=130)
