#!/usr/bin/env python3
"""Trains a small fully connected network (64 -> 32 -> 10) on 8x8 digit images, converts it to int8 and runs
the 400 test images on the RTL: accuracy, and clocks per image for different batch sizes."""
import warnings
import numpy as np
from sklearn.datasets import load_digits
from sklearn.neural_network import MLPClassifier
import rtl

warnings.filterwarnings("ignore")
N = 8
x, t = load_digits(return_X_y=True)
x = x / 16.0
order = np.random.default_rng(1).permutation(len(x))
tr, te = order[:-400], order[-400:]
net = MLPClassifier((32,), alpha=1e-3, max_iter=300, random_state=1).fit(x[tr], t[tr])
(w1, w2), (b1, b2) = net.coefs_, net.intercepts_
hidden = np.maximum(x @ w1 + b1, 0)
logits = hidden @ w2 + b2
print(f"accuracy in floating point: {(logits[te].argmax(1) == t[te]).mean():.2%}")

# int8: activations with one scale and zero point, weights with one scale per output channel
s0, z0 = 1 / 255, -128                                      # 0..1     -> -128..127
s1, z1 = hidden[tr].max() / 255, -128                       # 0..max   -> -128..127
lo, hi = logits[tr].min(), logits[tr].max()
s2 = (hi - lo) / 255
z2 = int(round(-128 - lo / s2))


def quant(w, b, si, so):
    sw = np.abs(w).max(0) / 127
    mult, shift = rtl.to_scale(si * sw / so)
    return np.round(w / sw).astype(int), np.round(b / (si * sw)).astype(int), mult, shift


l1, l2 = quant(w1, b1, s0, s1), quant(w2, b2, s1, s2)
xq = np.clip(np.round(x / s0) + z0, -128, 127).astype(np.int8)

for fast in (0, 1):
    exe = rtl.build(N, fast)
    for m in (1, 2, 4, 8, 16):
        p = rtl.Program(N)
        p.weights(0, 0, *l1, z0)                            # loaded once for all batches
        p.weights(256, 4, *l2, z1)
        for i in range(0, 400, m):
            p.matrix(0, xq[te[i:i+m]])                      # 8 blocks in, 4 hidden, 2 out
            p.layer(0, 8*m, 0, 0, m, 64, 32, z1, lo=z1)     # lower limit = zero point: ReLU
            p.layer(8*m, 12*m, 256, 4, m, 32, 10, z2)
            p.wait()
            p.read(12*m, m, 10)
        res, clk = p.run(exe, "digits")
        y = np.concatenate(res)
        assert len(set(clk)) == 1
        acc = (y.argmax(1) == t[te]).mean()
        busy = (64*32 + 32*10) * m / (clk[0] * N * N)
        print(f"{'tagged' if fast else 'shift '} loading, batch {m:2d}: {clk[0]:4d} clocks per batch, "
              f"{clk[0]/m:6.1f} per image, multipliers doing useful work {busy:5.1%}, accuracy {acc:.2%}")
