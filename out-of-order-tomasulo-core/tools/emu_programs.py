#!/usr/bin/env python3
"""Random RV32IM programs with their results from Unicorn, an emulator built from QEMU.
  emu_programs.py <count> <dir>     writes p0.hex ... and expect.txt (one checksum per program)
Each program ends by adding up all registers and the data area, and writes the sum to
0x80001000. So the reference model of the testbench is checked by somebody else's code."""
import random
import sys
from unicorn import Uc, UC_ARCH_RISCV, UC_MODE_RISCV32, UC_HOOK_MEM_WRITE

DATA = 0x4000


def I(imm, rs1, f3, rd, op=0x13): return (imm & 0xFFF) << 20 | rs1 << 15 | f3 << 12 | rd << 7 | op
def R(f7, rs2, rs1, f3, rd): return f7 << 25 | rs2 << 20 | rs1 << 15 | f3 << 12 | rd << 7 | 0x33
def S(imm, rs2, rs1, f3): return (imm >> 5 & 127) << 25 | rs2 << 20 | rs1 << 15 | f3 << 12 | (imm & 31) << 7 | 0x23
def U(imm, rd, op=0x37): return (imm & 0xFFFFF) << 12 | rd << 7 | op
def B(o, rs2, rs1, f3):
    return ((o >> 12 & 1) << 31 | (o >> 5 & 63) << 25 | rs2 << 20 | rs1 << 15 | f3 << 12
            | (o >> 1 & 15) << 8 | (o >> 11 & 1) << 7 | 0x63)
def J(o, rd):
    return ((o >> 20 & 1) << 31 | (o >> 1 & 1023) << 21 | (o >> 11 & 1) << 20 | (o >> 12 & 255) << 12 | rd << 7 | 0x6F)


def make(rng):
    # x1..x15 random, x16 = data address, x17 = loop counter, x18 = computed address
    p = [J(0x40, 0)] + [0x13] * 15
    for r in range(1, 16):
        v = rng.choice([0, 1, 0xFFFFFFFF, 0x80000000, rng.getrandbits(32), rng.getrandbits(32)])
        p += [U((v + 0x800) >> 12, r), I(v, r, 0, r)]
    p += [U(DATA >> 12, 16)]
    reg = lambda: rng.randrange(0, 16)
    for _ in range(rng.randrange(4, 9)):                    # a few loops
        p.append(I(rng.randrange(2, 12), 0, 0, 17))
        top = len(p)
        for _ in range(rng.randrange(20, 60)):
            k = rng.random()
            if k < 0.30:
                f = rng.randrange(8)
                p.append(R(0x20 if f in (0, 5) and rng.random() < 0.5 else 0, reg(), reg(), f, reg()))
            elif k < 0.45:
                f = rng.randrange(8)
                imm = rng.getrandbits(12)
                if f == 1: imm &= 31
                if f == 5: imm = imm & 31 | rng.choice([0, 0x400])
                p.append(I(imm, reg(), f, reg()))
            elif k < 0.60:
                p.append(R(1, reg(), reg(), rng.randrange(8), reg()))
            elif k < 0.88:
                base = 16
                if rng.random() < 0.4:                      # address known late
                    p += [I(0x3C, reg(), 7, 18), R(0, 16, 18, 0, 18)]
                    base = 18
                sz = rng.randrange(3)
                off = rng.randrange(0, 64) >> sz << sz
                if rng.random() < 0.5: p.append(S(off, reg(), base, sz))
                else: p.append(I(off, base, sz + (4 if sz < 2 and rng.random() < 0.5 else 0), reg(), 0x03))
            elif k < 0.97:                                  # skip the next instruction, or not
                p += [B(8, reg(), reg(), rng.choice([0, 1, 4, 5, 6, 7])), R(0, reg(), reg(), 0, reg())]
            else:
                p += [U(0, 18, 0x17), I(12, 18, 0, reg(), 0x67), I(1, reg(), 0, reg())]
        p.append(I(-1, 17, 0, 17))
        p.append(B(4 * (top - len(p)), 0, 17, 1))
    for r in range(2, 16): p += [I(5, 1, 1, 18), R(0, 18, 1, 0, 1), R(0, r, 1, 4, 1)]
    p += [I(32, 0, 0, 17)]                                  # 128 bytes of data
    top = len(p)
    p += [I(0, 16, 2, 2, 0x03), I(5, 1, 1, 18), R(0, 18, 1, 0, 1), R(0, 2, 1, 4, 1), I(4, 16, 0, 16), I(-1, 17, 0, 17)]
    p.append(B(4 * (top - len(p)), 0, 17, 1))
    p += [U(0x80001, 3), S(0, 1, 3, 2), J(0, 0)]
    assert len(p) * 4 < DATA
    return p


def emulate(words):
    uc = Uc(UC_ARCH_RISCV, UC_MODE_RISCV32)
    uc.mem_map(0, 0x10000)
    uc.mem_map(0x80001000, 0x1000)
    uc.mem_write(0, b"".join(w.to_bytes(4, "little") for w in words))
    out = []

    def hook(u, access, addr, size, value, data):
        out.append(value & 0xFFFFFFFF)
        u.emu_stop()
    uc.hook_add(UC_HOOK_MEM_WRITE, hook, begin=0x80001000, end=0x80001FFF)
    uc.emu_start(0, 0xFFF0, count=1_000_000)
    assert len(out) == 1, "the program did not end"
    return out[0]


if __name__ == "__main__":
    count, d = int(sys.argv[1]), sys.argv[2]
    rng = random.Random(2026)
    with open(d + "/expect.txt", "w") as e:
        for n in range(count):
            p = make(rng)
            e.write("%08x\n" % emulate(p))
            with open("%s/p%d.hex" % (d, n), "w") as f:
                f.writelines("%08x\n" % w for w in p)
