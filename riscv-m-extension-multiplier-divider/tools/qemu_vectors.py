#!/usr/bin/env python3
"""Runs real M-extension instructions in Unicorn (the processor emulator taken from QEMU)
and records operands and results. Usage: qemu_vectors.py <32|64> <count> <out file>
Needs: pip install unicorn"""
import random
import struct
import sys
from unicorn import Uc, UC_ARCH_RISCV, UC_MODE_RISCV32, UC_MODE_RISCV64

X, COUNT, OUT = int(sys.argv[1]), int(sys.argv[2]), sys.argv[3]
OPS = [(f, 0) for f in range(8)] + ([(f, 1) for f in (0, 4, 5, 6, 7)] if X == 64 else [])
CODE, DATA, BATCH = 0x10000, 0x100000, 4096
B, FMT, LD = X // 8, "<%dQ" if X == 64 else "<%dI", 3 if X == 64 else 2
MASK = (1 << X) - 1


def i_type(imm, rs1, f3, rd, op):
    return (imm & 0xFFF) << 20 | rs1 << 15 | f3 << 12 | rd << 7 | op


def program():
    """for each pair at x10: every instruction once, results stored after the pair"""
    size = B * (2 + len(OPS))
    code = [i_type(0, 10, LD, 5, 0x03), i_type(B, 10, LD, 6, 0x03)]
    for k, (f3, w) in enumerate(OPS):
        code.append(1 << 25 | 6 << 20 | 5 << 15 | f3 << 12 | 7 << 7 | (0x3B if w else 0x33))
        off = B * (2 + k)
        code.append((off >> 5) << 25 | 7 << 20 | 10 << 15 | LD << 12 | (off & 31) << 7 | 0x23)
    code += [i_type(size, 10, 0, 10, 0x13), i_type(-1, 11, 0, 11, 0x13)]
    off = -4 * len(code)
    code.append((off >> 12 & 1) << 31 | (off >> 5 & 63) << 25 | 11 << 15 | 1 << 12 |
                (off >> 1 & 15) << 8 | (off >> 11 & 1) << 7 | 0x63)          # bne x11, x0, start
    return struct.pack("<%dI" % len(code), *code), size


def operand(g):
    k = g.randrange(12)
    v = g.getrandbits(X)
    if k == 0:
        return g.choice([0, 1, 2, 3, MASK, MASK - 1, 1 << (X - 1), (1 << (X - 1)) - 1, 0x80000000, 0xFFFFFFFF, 0x7FFFFFFF])
    if k < 5:
        v >>= g.randrange(X)
    elif k < 8:
        v = -(v >> g.randrange(X))
    return v & MASK


g = random.Random(X)
prog, size = program()
uc = Uc(UC_ARCH_RISCV, UC_MODE_RISCV64 if X == 64 else UC_MODE_RISCV32)
uc.mem_map(CODE, 0x1000)
uc.mem_map(DATA, (BATCH * size + 0xFFF) & ~0xFFF)
uc.mem_write(CODE, prog)
from unicorn.riscv_const import UC_RISCV_REG_X10, UC_RISCV_REG_X11
total, words = 0, size // B
with open(OUT, "w") as f:
    while total < COUNT:
        mem = []
        for _ in range(BATCH):
            mem += [operand(g), operand(g)] + [0x5A5A] * len(OPS)
        uc.mem_write(DATA, struct.pack(FMT % len(mem), *mem))
        uc.reg_write(UC_RISCV_REG_X10, DATA)
        uc.reg_write(UC_RISCV_REG_X11, BATCH)
        uc.emu_start(CODE, CODE + len(prog))
        res = struct.unpack(FMT % len(mem), uc.mem_read(DATA, BATCH * size))
        for i in range(BATCH):
            row = res[i * words:(i + 1) * words]
            for (f3, w), r in zip(OPS, row[2:]):
                f.write("%d %d %x %x %x\n" % (f3, w, row[0], row[1], r))
                total += 1
print("RV%d: %d results recorded from the emulator" % (X, total))
