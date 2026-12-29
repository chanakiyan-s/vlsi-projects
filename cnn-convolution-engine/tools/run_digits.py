#!/usr/bin/env python3
"""Classifies 400 test digits on the RTL, one layer after the other, and draws docs/digits.png."""
import numpy as np
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from digits_data import load
from rtl import ROOT, Layer, build, job, run

_, _, x, y = load()
d = np.load(f"{ROOT}/tools/digits_model.npz")
layers = []
for i, (pad, pool) in enumerate([(1, 0), (0, 1), (0, 0)]):
    zi, zo = (int(v) for v in d[f"z{i}"])
    layers.append(Layer(d[f"w{i}"], d[f"b{i}"], d[f"m{i}"], d[f"s{i}"], zi, zo, zo if i < 2 else -128, 127, pad=pad, pool=pool))


def model(L, im):                               # integer model in numpy, [h, w, c]
    v = np.pad(im - L.zi, ((L.pad, L.pad), (L.pad, L.pad), (0, 0)))
    v = np.lib.stride_tricks.sliding_window_view(v, (3, 3), (0, 1))
    r = np.einsum("hwcrk,ocrk->hwo", v, L.w) + L.bias
    r = np.clip(((r * L.mult + (1 << (L.shift - 1))) >> L.shift) + L.zo, L.amin, L.amax)
    if L.pool:
        h, w = r.shape[0] // 2, r.shape[1] // 2
        r = r[:2*h, :2*w].reshape(h, 2, w, 2, -1).max((1, 3))
    return r


exe = build(4)
images, maps, total, wrong = [im[:, :, None] for im in x], [], 0, 0
for i, L in enumerate(layers):
    res = run(exe, [job(L, images)])
    want = [model(L, im) for im in images]
    images = [got.reshape(w.shape) for (got, _), w in zip(res, want)]
    wrong += sum(int((a != b).sum()) for a, b in zip(images, want))
    cyc = {c for _, c in res}
    macs = np.prod(want[0].shape[:2]) * (4 if L.pool else 1) * L.w.size
    print(f"layer {i+1}: {L.w.shape[1]:2d} -> {L.w.shape[0]:2d} channels, {macs:6d} MACs, {max(cyc)} clocks per image")
    assert len(cyc) == 1
    total += max(cyc)
    maps.append(images)
label = np.array([im.reshape(-1).argmax() for im in images])
print(f"values different from the numpy model: {wrong}")
print(f"accuracy: float {100*float(d['float_acc']):.2f}%, RTL int8 {100*np.mean(label == y):.2f}% ({(label == y).sum()} of {len(y)})")
print(f"{total} clocks per image, without loading weights")

# Picture: input, feature maps and scores of three digits
fig, ax = plt.subplots(3, 4, figsize=(11, 6.2), width_ratios=[1, 2.05, 2.4, 1.7])
for row, k in enumerate([int(np.where((y == t) & (label == t))[0][0]) for t in (3, 6, 8)]):
    a = ax[row]
    a[0].imshow(x[k], cmap="gray")
    def tile(m, n):                             # channels side by side, separated by a gap
        h, w, c = m.shape
        g = np.full((c // n * (h + 1) - 1, n * (w + 1) - 1), np.nan)
        for j in range(c):
            r, q = divmod(j, n)
            g[r*(h+1):r*(h+1)+h, q*(w+1):q*(w+1)+w] = m[:, :, j]
        return g
    a[1].imshow(tile(maps[0][k], 4), cmap="viridis")
    a[2].imshow(tile(maps[1][k], 8), cmap="viridis")
    s = maps[2][k].reshape(-1)
    a[3].bar(range(10), s + 128, color=["#d95f02" if j == label[k] else "#9aa5b1" for j in range(10)])
    a[3].set_xticks(range(10))
    a[3].set_yticks([])
    for sp in ("top", "right", "left"):
        a[3].spines[sp].set_visible(False)
    for j in range(3):
        a[j].axis("off")
for a, t in zip(ax[0], ["Input 8 x 8", "Layer 1: 8 maps, 8 x 8", "Layer 2 after pooling: 16 maps, 3 x 3", "Layer 3: score per digit"]):
    a.set_title(t, fontsize=10)
plt.tight_layout()
plt.savefig(f"{ROOT}/docs/digits.png", dpi=130)
raise SystemExit(wrong != 0)
