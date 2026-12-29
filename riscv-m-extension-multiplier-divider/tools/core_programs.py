#!/usr/bin/env python3
"""Expected results for the pipeline test, from the processor emulator Unicorn (QEMU).
  core_programs.py random <count> <dir>   random RV32IM programs p0.hex ... with p0.exp ...
  core_programs.py bench <hex> <exp>      expected results of a benchmark program
Needs: pip install unicorn"""
import random
import sys
from unicorn import Uc, UC_ARCH_RISCV, UC_MODE_RISCV32, UC_HOOK_MEM_WRITE


def emulate(words, count):
    uc = Uc(UC_ARCH_RISCV, UC_MODE_RISCV32)
    uc.mem_map(0, 0x4000)
    uc.mem_write(0, b"".join(w.to_bytes(4, "little") for w in words))
    ended = []

    def hook(u, access, addr, size, value, data):
        if addr == 0x3FFC:
            ended.append(1)
            u.emu_stop()
    uc.hook_add(UC_HOOK_MEM_WRITE, hook)
    uc.emu_start(0, 0x3FF0, count=5_000_000)
    assert ended, "the program did not end"
    return [int.from_bytes(uc.mem_read(0x3000 + 4 * i, 4), "little") for i in range(count)]


def dump(path, words):
    with open(path, "w") as f:
        f.writelines("%08x\n" % w for w in words)


def I(imm, rs1, f3, rd, op): return (imm & 0xFFF) << 20 | rs1 << 15 | f3 << 12 | rd << 7 | op
def R(f7, rs2, rs1, f3, rd): return f7 << 25 | rs2 << 20 | rs1 << 15 | f3 << 12 | rd << 7 | 0x33
def S(imm, rs2, rs1, f3): return (imm >> 5 & 127) << 25 | rs2 << 20 | rs1 << 15 | f3 << 12 | (imm & 31) << 7 | 0x23
def U(imm, rd): return (imm & 0xFFFFF) << 12 | rd << 7 | 0x37
def B(off, rs2, rs1, f3):
    return ((off >> 12 & 1) << 31 | (off >> 5 & 63) << 25 | rs2 << 20 | rs1 << 15 | f3 << 12
            | (off >> 1 & 15) << 8 | (off >> 11 & 1) << 7 | 0x63)


def program(g, length):
    """few registers, so that almost every instruction depends on the ones just before it"""
    regs = [5, 6, 7, 8, 9]
    p = [U(2, 31)]                                              # x31 = 0x2000, data
    for r in regs:
        p += [U(g.getrandbits(20), r), I(g.getrandbits(12), r, 0, r, 0x13)]
    pick = lambda: g.choice(regs + [0]) if g.random() < 0.15 else g.choice(regs)
    last = (5, 6, 0)
    for _ in range(length):
        k = g.random()
        rd, a, b = pick(), pick(), pick()
        if k < 0.35:
            p.append(R(1, b, a, g.randrange(8), rd))
            last = (a, b, g.randrange(4))
        elif k < 0.50:                                          # partner instruction, may be fused
            a, b, _ = last
            f3 = g.choice([0, 1, 4, 6, 5, 7])
            p.append(R(1, b, a, f3, rd))
        elif k < 0.65:
            f3 = g.randrange(8)
            p.append(R(g.choice([0, 32]) if f3 in (0, 5) else 0, b, a, f3, rd))
        elif k < 0.72:
            p.append(I(g.getrandbits(12), a, g.choice([0, 2, 3, 4, 6, 7]), rd, 0x13))
        elif k < 0.76:
            p.append(I(g.randrange(32), a, 5, rd, 0x13))        # small numbers for the divider
        elif k < 0.80:
            p.append(U(g.getrandbits(20), rd))
        elif k < 0.90:
            p.append(I(4 * g.randrange(8), 31, 2, rd, 0x03))
        elif k < 0.95:
            p.append(S(4 * g.randrange(8), b, 31, 2))
        else:                                                   # forward branch over 1 to 3
            p.append(B(4 * g.randrange(2, 5), b, a, g.choice([0, 1, 4, 5, 6, 7])))
    p += [0x13] * 4
    p.append(U(3, 30))
    p += [S(4 * i, r, 30, 2) for i, r in enumerate(regs)]
    for i in range(8):
        p += [I(4 * i, 31, 2, 5, 0x03), S(4 * (len(regs) + i), 5, 30, 2)]
    p += [U(4, 30), S(-4, 5, 30, 2), 0x6F]                      # store to 0x3FFC, then loop
    return p


if sys.argv[1] == "bench":
    words = [int(x, 16) for x in open(sys.argv[2])]
    dump(sys.argv[3], emulate(words, 4))
else:
    g = random.Random(32)
    for i in range(int(sys.argv[2])):
        p = program(g, 600)
        dump("%s/p%d.hex" % (sys.argv[3], i), p)
        dump("%s/p%d.exp" % (sys.argv[3], i), emulate(p, 13))
