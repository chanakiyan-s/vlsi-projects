#!/usr/bin/env python3
"""Clocks and multiplier use of three typical layers for 1 to 16 lanes."""
import numpy as np
from rtl import Layer, build, job, run

rng = np.random.default_rng(3)


def layer(ci, co, dw=0):
    return Layer(rng.integers(-128, 128, (co, 1 if dw else ci, 3, 3)), np.zeros(co), np.full(co, 40000),
                 np.full(co, 28), 0, 0, -128, 127, pad=1, dw=dw)


N = 28
tests = [("16 -> 32 channels", layer(16, 32), 16), ("1 -> 16 channels", layer(1, 16), 1),
         ("depthwise, 32 channels", layer(32, 32, 1), 32)]
print(f"{N} x {N} image, padding 1, stride 1. Use = share of the 9 x PO multipliers busy")
for po in (1, 2, 4, 8, 16):
    exe = build(po)
    res = run(exe, [job(L, [rng.integers(-128, 128, (N, N, ci))]) for _, L, ci in tests])
    print(f"PO={po:2d}: " + " | ".join(f"{name}: {c} clocks, {100*N*N*L.w.size/(c*9*po):.1f}%"
                                      for (name, L, _), (_, c) in zip(tests, res)))
