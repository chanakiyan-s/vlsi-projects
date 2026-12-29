#!/usr/bin/env python3
"""Second opinion on the simulation. Run "make sim" first, then "make crosscheck".
1. Recalculates every result of all four architectures with numpy.convolve.
2. Checks that the constant in rtl/fir_filter.v is the one gen_coefs.py designs.
3. Measures the frequency response from the sine waves that went through the RTL.
4. Shows what fewer coefficient bits do to the filter, and draws docs/response.png."""
import sys
import numpy as np
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from gen_coefs import ideal, quantise, verilog, FPASS, FSTOP

ok = True
h = quantise(ideal(), 16)


def model(x):
    acc = np.convolve(x, h)[:len(x)]                    # exact 64-bit integers
    y = np.rint(acc / 32768.0).astype(np.int64)         # rint also rounds ties to even
    return np.clip(y, -32768, 32767)


def load(name):
    """Splits the file at every reset into (tones?, inputs, outputs)."""
    runs = []
    for line in open(f"sim/{name}.txt"):
        c, v = line.split()
        if c == "r":
            runs.append([False, [], []])
        elif c == "t":
            runs[-1][0] = True
        else:
            runs[-1][1 if c == "i" else 2].append(int(v))
    return runs


measured = None
for name in ("direct", "transposed", "symmetric", "serial"):
    n = bad = 0
    for tones, x, y in load(name):
        if not y:
            continue
        e = model(np.array(x))[:len(y)]
        bad += int((e != np.array(y)).sum())
        n += len(y)
        if tones:
            x, y = np.array(x).reshape(25, 300)[:, 100:], np.array(y).reshape(25, 300)[:, 100:]
            f = np.arange(25) / 50
            w = np.exp(-2j * np.pi * np.outer(f, np.arange(200)))
            g = np.abs((y * w).sum(1)) / np.abs((x * w).sum(1))
            ok &= measured is None or np.array_equal(g, measured)
            measured = g
    print(f"{name:<10} {n} results, {bad} mismatches with numpy")
    ok &= bad == 0 and n > 10000

same = "".join(verilog(h, 16).split()) in "".join(open("rtl/fir_filter.v").read().split())
print("coefficients in rtl/fir_filter.v equal the designed ones:", same)
ok &= same

db = lambda v: 20 * np.log10(np.maximum(np.abs(v), 1e-7))
grid = np.linspace(0, 0.5, 5001)
resp = lambda c: np.abs(np.exp(-2j * np.pi * np.outer(grid, np.arange(len(c)))) @ (c / c.sum()))
print("\ncoefficient bits | passband ripple dB | stopband attenuation dB")
curves = {}
for bits in (8, 10, 12, 14, 16, 0):
    c = quantise(ideal(), bits) if bits else ideal()
    r = curves[bits] = db(resp(c))
    print(f"{bits or 'no rounding':>16} | {np.abs(r[grid <= FPASS]).max():18.3f} | {-r[grid >= FSTOP].max():10.1f}")

f = np.arange(25) / 50
want = np.interp(f, grid, resp(h))
print("\nmeasured on the RTL, sine wave of 0.6 x full scale")
print("frequency / fs :", " ".join(f"{v:6.2f}" for v in f[::2]))
print("gain dB        :", " ".join(f"{v:6.1f}" for v in db(measured)[::2]))
err = np.abs(measured - want).max()
print(f"largest difference between measured and calculated gain: {err:.2e} (one LSB of the tone is {1/19661:.1e})")
ok &= err < 1 / 19661

fig, ax = plt.subplots(figsize=(10, 5))
ax.axvspan(0, FPASS, color="#f1f1f1", lw=0)
ax.axvspan(FSTOP, 0.5, color="#f1f1f1", lw=0)
ax.plot(grid, curves[8], color="#f47230", lw=2, label="8-bit coefficients (calculated)")
ax.plot(grid, curves[16], color="#257de0", lw=2, label="16-bit coefficients (calculated)")
ax.plot(f, db(measured), "o", color="#191919", ms=7, mec="white", mew=1.5, label="measured on the RTL, 16-bit")
ax.text(FPASS / 2, -112, "passband", ha="center", color="#666666")
ax.text((FSTOP + 0.5) / 2, -112, "stopband", ha="center", color="#666666")
ax.set(xlim=(0, 0.5), ylim=(-118, 6), xlabel="frequency / sample rate", ylabel="gain (dB)")
ax.set_title("Low-pass filter response: 8 coefficient bits are not enough", loc="left", color="#191919")
ax.grid(color="#e4e4e4", lw=0.7)
ax.set_axisbelow(True)
for s in ("top", "right"):
    ax.spines[s].set_visible(False)
ax.legend(frameon=False, loc="upper right")
fig.tight_layout()
fig.savefig(sys.argv[1], dpi=130)
print("CROSSCHECK PASSED" if ok else "CROSSCHECK FAILED")
sys.exit(not ok)
