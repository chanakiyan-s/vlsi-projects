"""Bit-exact model of the FFT arithmetic in numpy, written recursively.

fft(x, sched, inverse) works on int64 arrays of shape (frames, N) and returns
(re, im, clamped) in natural bin order. It shares no code with the testbench.
"""
import numpy as np


class Model:
    def __init__(self, w, tw, rnd):
        self.w, self.tw, self.rnd = w, tw, rnd
        self.hi, self.lo = 2 ** (w - 1) - 1, -2 ** (w - 1)

    def _fit(self, v, sh):
        """Divide by 2^sh, round once, clamp."""
        if sh:
            if self.rnd == 0:
                v = v >> sh
            elif self.rnd == 1:
                v = (v + (1 << (sh - 1))) >> sh
            else:                                    # half to even
                q = (v + (1 << (sh - 1))) >> sh
                tie = (v & ((1 << sh) - 1)) == (1 << (sh - 1))
                v = np.where(tie, q & ~1, q)
        c = np.clip(v, self.lo, self.hi)
        return c, c != v

    def _dif(self, re, im, ov, sched):
        n = re.shape[1]
        if n == 1:
            return re, im, ov
        h, s = n // 2, sched & 1
        k = np.arange(h)
        one = 2 ** (self.tw - 2)
        w = np.exp(-2j * np.pi * k / n) * one
        c, d = np.rint(w.real).astype(np.int64), np.rint(w.imag).astype(np.int64)
        ar, br, ai, bi = re[:, :h], re[:, h:], im[:, :h], im[:, h:]
        o = ov[:, :h] | ov[:, h:]
        ur, o1 = self._fit(ar + br, s)
        ui, o2 = self._fit(ai + bi, s)
        dr, di = ar - br, ai - bi
        lr, o3 = self._fit(dr * c - di * d, self.tw - 2 + s)
        li, o4 = self._fit(dr * d + di * c, self.tw - 2 + s)
        even = self._dif(ur, ui, o | o1 | o2, sched >> 1)      # bins 0, 2, 4 ...
        odd = self._dif(lr, li, o | o3 | o4, sched >> 1)       # bins 1, 3, 5 ...
        out = []
        for e, f in zip(even, odd):
            y = np.empty((re.shape[0], n), dtype=e.dtype)
            y[:, 0::2], y[:, 1::2] = e, f
            out.append(y)
        return tuple(out)

    def fft(self, re, im, sched, inverse=False):
        re, im = np.atleast_2d(re).astype(np.int64), np.atleast_2d(im).astype(np.int64)
        ov = np.zeros(re.shape, dtype=bool)
        if inverse:
            i, r, o = self._dif(im, re, ov, sched)
            return r, i, o
        return self._dif(re, im, ov, sched)
