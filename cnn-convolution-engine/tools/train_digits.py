#!/usr/bin/env python3
"""Trains a small CNN for 8x8 handwritten digits in numpy and quantises it to
int8. Writes tools/digits_model.npz. Needed only to change the model.

Network: conv 1->8 (padding) - ReLU - conv 8->16 - ReLU - max pool - conv 16->10.
The last convolution sees a 3x3 image, so it is a fully connected layer.
"""
import numpy as np
from numpy.lib.stride_tricks import sliding_window_view
from digits_data import load
from rtl import ROOT, quantise_scale

rng = np.random.default_rng(1)
SHAPES = [(8, 1), (16, 8), (10, 16)]
PADS = [1, 0, 0]


def windows(x, pad):                            # [n, c, h, w] -> [n, c, h', w', 3, 3]
    return sliding_window_view(np.pad(x, ((0, 0), (0, 0), (pad, pad), (pad, pad))), (3, 3), (2, 3))


def forward(par, x):
    keep = []
    for i, (w, b) in enumerate(par):
        v = windows(x, PADS[i])
        y = np.einsum("nchwrk,ocrk->nohw", v, w, optimize=True) + b[:, None, None]
        r = np.maximum(y, 0) if i < 2 else y
        p = r
        if i == 1:
            n, c, h, z = r.shape
            p = r.reshape(n, c, h // 2, 2, z // 2, 2).max((3, 5))
        keep.append((x, v, y, r, p))
        x = p
    return x[:, :, 0, 0], keep


def backward(par, keep, d):
    d, grads = d[:, :, None, None], [None] * 3
    for i in (2, 1, 0):
        x, v, y, r, p = keep[i]
        if i == 1:
            up = d.repeat(2, 2).repeat(2, 3)
            d = up * (r == p.repeat(2, 2).repeat(2, 3))
        if i < 2:
            d = d * (y > 0)
        grads[i] = (np.einsum("nohw,nchwrk->ocrk", d, v, optimize=True), d.sum((0, 2, 3)))
        if i:                                   # gradient for the input: spread every output back
            g = np.zeros_like(x)
            for a in range(3):
                for b in range(3):
                    g[:, :, a:a + d.shape[2], b:b + d.shape[3]] += np.einsum("nohw,oc->nchw", d, par[i][0][:, :, a, b])
            d = g
    return grads


def main():
    xtr, ytr, xte, yte = load()
    f = lambda x: (x[:, None] + 128.0) / 256
    par = [(rng.normal(0, np.sqrt(2 / (9 * ci)), (co, ci, 3, 3)), np.zeros(co)) for co, ci in SHAPES]
    m = [[np.zeros_like(a) for a in p] for p in par]
    v = [[np.zeros_like(a) for a in p] for p in par]
    t = 0
    for epoch in range(60):
        lr = 3e-3 * 0.95 ** epoch
        order = rng.permutation(len(xtr))
        for k in range(0, len(order), 32):
            idx = order[k:k + 32]
            out, keep = forward(par, f(xtr[idx]))
            e = np.exp(out - out.max(1, keepdims=True))
            e /= e.sum(1, keepdims=True)
            e[np.arange(len(idx)), ytr[idx]] -= 1
            grads = backward(par, keep, e / len(idx))
            t += 1
            for i in range(3):
                new = []
                for j in range(2):
                    g = grads[i][j] + (2e-4 * par[i][j] if j == 0 else 0)
                    m[i][j] = 0.9 * m[i][j] + 0.1 * g
                    v[i][j] = 0.999 * v[i][j] + 0.001 * g * g
                    new.append(par[i][j] - lr * m[i][j] / (1 - 0.9 ** t) / (np.sqrt(v[i][j] / (1 - 0.999 ** t)) + 1e-8))
                par[i] = tuple(new)
    acc = np.mean(forward(par, f(xte))[0].argmax(1) == yte)
    print(f"float accuracy: {100*acc:.2f}% on {len(yte)} test images")

    # Quantise: value ranges come from training images only
    _, keep = forward(par, f(xtr))
    out, sx, zx = dict(float_acc=acc), 1 / 256, -128
    for i, (w, b) in enumerate(par):
        lo, hi = min(0, keep[i][3].min()), keep[i][3].max()
        sy = (hi - lo) / 255
        zy = int(round(-128 - lo / sy))
        sw = abs(w).max((1, 2, 3)) / 127        # one scale per output channel
        ms = [quantise_scale(sx * s / sy) for s in sw]
        out.update({f"w{i}": np.round(w / sw[:, None, None, None]).astype(np.int8),
                    f"b{i}": np.round(b / (sx * sw)).astype(np.int32),
                    f"m{i}": [a for a, _ in ms], f"s{i}": [s for _, s in ms], f"z{i}": [zx, zy]})
        sx, zx = sy, zy
    np.savez_compressed(f"{ROOT}/tools/digits_model.npz", **out)


main()
