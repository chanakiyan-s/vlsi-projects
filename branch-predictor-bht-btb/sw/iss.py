#!/usr/bin/env python3
"""RV32I instruction set simulator, the reference for the CPU test. One
instruction at a time: no pipeline, no prediction. Writes the same trace as
tb/cpu_tb.v and stops at a store to address 0x400."""


def sx(v, bits):
    v &= (1 << bits) - 1
    return v - (1 << bits) if v >> (bits - 1) else v


def run(words, limit=2_000_000):
    M = 0xFFFFFFFF
    x, mem, pc, trace = [0] * 32, bytearray(4096), 0, []
    rom = list(words) + [0x13] * (1024 - len(words))
    for _ in range(limit):
        i = rom[(pc >> 2) & 1023]
        op, rd, f3, rs1, rs2, f7 = i & 127, i >> 7 & 31, i >> 12 & 7, i >> 15 & 31, i >> 20 & 31, i >> 25
        a, b, nxt, res = x[rs1], x[rs2], (pc + 4) & M, None
        imm_i = sx(i >> 20, 12)
        if op in (0x33, 0x13):
            v = b if op == 0x33 else imm_i & M
            alt = f7 == 0x20 and (op == 0x33 or f3 == 5)
            res = {0: a - v if alt else a + v, 1: a << (v & 31), 2: int(sx(a, 32) < sx(v, 32)), 3: int(a < v),
                   4: a ^ v, 5: (sx(a, 32) if alt else a) >> (v & 31), 6: a | v, 7: a & v}[f3]
        elif op == 0x37: res = i & 0xFFFFF000
        elif op == 0x17: res = pc + (i & 0xFFFFF000)
        elif op == 0x6F:
            res = pc + 4
            nxt = pc + sx((i >> 31) << 20 | (i >> 12 & 255) << 12 | (i >> 20 & 1) << 11 | (i >> 21 & 1023) << 1, 21)
        elif op == 0x67: res, nxt = pc + 4, (a + imm_i) & ~1
        elif op == 0x63:
            t = {0: a == b, 1: a != b, 4: sx(a, 32) < sx(b, 32), 5: sx(a, 32) >= sx(b, 32), 6: a < b, 7: a >= b}[f3]
            if t:
                nxt = pc + sx((i >> 31) << 12 | (i >> 7 & 1) << 11 | (i >> 25 & 63) << 5 | (i >> 8 & 15) << 1, 13)
        elif op == 0x03:
            n = 1 << (f3 & 3)
            v = int.from_bytes(mem[(a + imm_i) % 4096:][:n], "little")
            res = v if f3 & 4 else sx(v, 8 * n)
        elif op == 0x23:
            ad = (a + sx(f7 << 5 | rd, 12)) & M
            if ad == 0x400:
                return trace, b, mem
            n = 1 << f3
            mem[ad % 4096:ad % 4096 + n] = (b & ((1 << 8 * n) - 1)).to_bytes(n, "little")
        if res is not None and rd:
            x[rd] = res & M
            trace.append("%08x x%d %08x" % (pc, rd, x[rd]))
        else:
            trace.append("%08x" % pc)
        pc = nxt & M
    raise RuntimeError("program does not end")
