#!/usr/bin/env python3
"""
mtbf.py - mean time between failures of a synchroniser.

    MTBF = exp(t / tau) / (T0 * f_clk * f_data)

t is the time the signal has to settle, tau and T0 belong to the flip-flop and come
from the library vendor. The values below are round example numbers, not those of a
real process. Use them to see the shape of the formula.

Usage: python3 tools/mtbf.py [tau_ps] [T0_ps]
"""
import math, sys
tau = float(sys.argv[1]) * 1e-12 if len(sys.argv) > 1 else 40e-12
T0 = float(sys.argv[2]) * 1e-12 if len(sys.argv) > 2 else 50e-12
lost = 100e-12          # clock-to-Q, setup and wire time that is lost in every stage
year = 365.25 * 24 * 3600
print(f"example flop: tau = {tau*1e12:.0f} ps, T0 = {T0*1e12:.0f} ps, {lost*1e12:.0f} ps lost per stage, data changes at f_clk / 4")
print(f"{'clock':>9} | " + " | ".join(f"{n} flops (years)" for n in (2, 3, 4)))
for f in (100e6, 500e6, 1e9, 1.5e9, 2e9):
    out = []
    for n in (2, 3, 4):
        t = (n - 1) * (1 / f - lost)
        ln = t / tau - math.log(T0 * f * f / 4) - math.log(year)
        out.append(f"{'1e%+04d' % math.floor(ln / math.log(10)):>15}")
    print(f"{f/1e6:6.0f}MHz | " + " | ".join(out))
