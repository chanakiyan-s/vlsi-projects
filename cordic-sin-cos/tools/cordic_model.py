#!/usr/bin/env python3
"""Bit-accurate numpy model of the RTL. Used by study.py and crosscheck.py.

It is written from the algorithm, not translated from the Verilog, and it takes
its constants from math.atan and math.sqrt, not from the RTL tables.
"""
import math
import numpy as np


def constants(w, pw, n, g):
    zf = max(w, pw) + g
    ang = [round(math.atan(2.0 ** -i) / (2 * math.pi) * 2 ** zf) for i in range(1, n + 1)]
    gain = math.prod(math.sqrt(1 + 4.0 ** -i) for i in range(1, n + 1))
    return zf, ang, round(2 ** (w - 2 + g) / gain)


def sincos(phase, w=16, pw=16, n=16, g=6):
    """phase: array of unsigned integers, 2**pw = one turn. Returns (sin, cos)."""
    zf, ang, x0 = constants(w, pw, n, g)
    phase = np.asarray(phase, dtype=np.int64)
    quarter = 1 << (pw - 2)
    quad = (phase + quarter // 2) // quarter           # nearest multiple of 90 degrees
    z = (phase - quad * quarter) << (zf - pw)          # what is left, -45 to +45 degrees
    x = np.full_like(phase, x0)
    y = np.zeros_like(phase)
    for i, a in enumerate(ang, start=1):
        d = np.where(z < 0, -1, 1)
        x, y, z = np.where(d > 0, x - (y >> i), x + (y >> i)), \
            np.where(d > 0, y + (x >> i), y - (x >> i)), z - d * a
    half = (1 << g) >> 1
    c, s = (x + half) >> g, (y + half) >> g
    q = quad % 4
    return (np.choose(q, [s, c, -s, -c]), np.choose(q, [c, -s, -c, s]))


def error(phase, s, c, w=16, pw=16):
    """Error against the true value, in output LSBs."""
    t = 2 * np.pi * np.asarray(phase) / 2.0 ** pw
    one = 2.0 ** (w - 2)
    return s - one * np.sin(t), c - one * np.cos(t)
