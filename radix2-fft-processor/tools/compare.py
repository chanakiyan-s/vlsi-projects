#!/usr/bin/env python3
"""Cost of both architectures with Yosys (generic gates).
RAM and ROM are counted in bits and are not part of the gate and flip-flop counts."""
import re
import subprocess

W = TW = 16


def cost(top, n, mul3=0, natural=1):
    par = f"-set LOGN {n} -set W {W} -set TW {TW} -set MUL3 {mul3}"
    if top == "fft_r2sdf":
        par += f" -set NATURAL {natural}"
    out = subprocess.run(["yosys", "-p", f"""
        read_verilog rtl/*.v; chparam {par} {top}; hierarchy -top {top}; proc; flatten; opt; stat
        memory -nomap; opt; wreduce; alumacc; opt; techmap; opt -fast; abc -fast; opt -fast; opt_clean; stat"""],
        capture_output=True, text=True, check=True).stdout
    a, b = out.split("Printing statistics.")[1:3]
    mem = int(re.search(r"Number of memory bits:\s+(\d+)", a).group(1))
    mul = re.search(r"\$mul\s+(\d+)", a)
    cells = [(c, int(k)) for c, k in re.findall(r"^\s+(\$_\w+_)\s+(\d+)", b, re.M)]
    ff = sum(k for c, k in cells if "DFF" in c)
    rom = 2 * TW * (sum(1 << g for g in range(2, n)) if top == "fft_r2sdf" else 1 << (n - 1))
    return int(mul.group(1)) if mul else 0, mem - rom, rom, sum(k for _, k in cells) - ff, ff


print(f"W = {W}, TW = {TW}")
print("design                          N   mult.  RAM bits  ROM bits    gates  flip-flops  clocks/frame")
for n in (4, 6, 8, 10):
    N = 1 << n
    for name, top, m3, nat, clk in (
            ("streaming, bit-reversed", "fft_r2sdf", 0, 0, N),
            ("streaming, natural order", "fft_r2sdf", 0, 1, N),
            ("streaming, natural, MUL3", "fft_r2sdf", 1, 1, N),
            ("one butterfly", "fft_iter", 0, 1, 2 * N + 1 + n * (N // 2 + 5)),
            ("one butterfly, MUL3", "fft_iter", 1, 1, 2 * N + 1 + n * (N // 2 + 5))):
        m, ram, rom, g, f = cost(top, n, m3, nat)
        print(f"{name:26s} {N:6d} {m:7d} {ram:9d} {rom:9d} {g:8d} {f:11d} {clk:13d}", flush=True)
