#!/usr/bin/env python3
"""Designs the default low-pass filter and prints its Verilog constant.
32 taps, equal ripple, passband 0 to 0.10 fs, stopband 0.20 to 0.50 fs.
Usage: python3 tools/gen_coefs.py"""
import numpy as np
from scipy.signal import remez

TAPS, FPASS, FSTOP = 32, 0.10, 0.20


def ideal(taps=TAPS):
    h = remez(taps, [0, FPASS, FSTOP, 0.5], [1, 0], weight=[1, 3], fs=1.0)
    return h / h.sum()


def quantise(h, bits):
    """Round to 1.(bits-1) fixed point, then nudge the centre pair so that the
    sum is exactly 1.0. A constant input then comes out unchanged."""
    q = np.round(h * 2 ** (bits - 1)).astype(np.int64)
    n = len(q)
    q[n // 2 - 1] += (2 ** (bits - 1) - q.sum()) // 2
    q[n // 2] = q[n // 2 - 1]
    assert q.sum() == 2 ** (bits - 1) and (q == q[::-1]).all()
    return q


def verilog(q, bits):
    digits = (bits + 3) // 4
    words = [f"{bits}'h{int(v) & (2 ** bits - 1):0{digits}X}" for v in q[::-1]]   # tap 0 is the lowest word
    rows = [", ".join(words[i:i + 8]) for i in range(0, len(words), 8)]
    return "{\n        " + ",\n        ".join(rows) + "}"


if __name__ == "__main__":
    q = quantise(ideal(), 16)
    print(verilog(q, 16))
    print("taps:", list(map(int, q)), " sum of |h|:", np.abs(q).sum() / 32768)
