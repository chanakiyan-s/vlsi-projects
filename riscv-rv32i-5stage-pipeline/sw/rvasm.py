#!/usr/bin/env python3
"""
rvasm.py - tiny two-pass RV32I assembler (no external toolchain needed)

  python3 sw/rvasm.py sw/test.S sw/program.hex

Supports all RV32I base instructions, labels, comments (# or //),
ABI register names, and pseudo-instructions:
  nop, li, mv, not, neg, j, jr, ret, call, beqz, bnez, blez, bgez, bltz, bgtz,
  bgt, ble, bgtu, bleu, seqz, snez
"""
import re
import sys

ABI = {"zero": 0, "ra": 1, "sp": 2, "gp": 3, "tp": 4, "t0": 5, "t1": 6, "t2": 7,
       "s0": 8, "fp": 8, "s1": 9, "a0": 10, "a1": 11, "a2": 12, "a3": 13, "a4": 14,
       "a5": 15, "a6": 16, "a7": 17, "s2": 18, "s3": 19, "s4": 20, "s5": 21, "s6": 22,
       "s7": 23, "s8": 24, "s9": 25, "s10": 26, "s11": 27, "t3": 28, "t4": 29,
       "t5": 30, "t6": 31}

R = {"add": (0, 0), "sub": (0, 0x20), "sll": (1, 0), "slt": (2, 0), "sltu": (3, 0),
     "xor": (4, 0), "srl": (5, 0), "sra": (5, 0x20), "or": (6, 0), "and": (7, 0)}
I_ALU = {"addi": 0, "slti": 2, "sltiu": 3, "xori": 4, "ori": 6, "andi": 7}
SHI = {"slli": (1, 0), "srli": (5, 0), "srai": (5, 0x20)}
LOAD = {"lb": 0, "lh": 1, "lw": 2, "lbu": 4, "lhu": 5}
STORE = {"sb": 0, "sh": 1, "sw": 2}
BR = {"beq": 0, "bne": 1, "blt": 4, "bge": 5, "bltu": 6, "bgeu": 7}


def reg(s):
    s = s.strip()
    if s in ABI:
        return ABI[s]
    m = re.fullmatch(r"x(\d+)", s)
    if m and int(m.group(1)) < 32:
        return int(m.group(1))
    raise ValueError("bad register " + s)


def num(s):
    return int(s.strip(), 0)


def expand(op, a):
    """Pseudo-instruction expansion -> list of (op, args)."""
    if op == "nop":
        return [("addi", ["x0", "x0", "0"])]
    if op == "li":
        v = num(a[1]) & 0xFFFFFFFF
        sv = v - (1 << 32) if v & 0x80000000 else v
        if -2048 <= sv < 2048:
            return [("addi", [a[0], "x0", str(sv)])]
        lo = v & 0xFFF
        lo = lo - 4096 if lo & 0x800 else lo
        hi = ((v - lo) >> 12) & 0xFFFFF
        out = [("lui", [a[0], str(hi)])]
        if lo:
            out.append(("addi", [a[0], a[0], str(lo)]))
        return out
    if op == "mv":   return [("addi", [a[0], a[1], "0"])]
    if op == "not":  return [("xori", [a[0], a[1], "-1"])]
    if op == "neg":  return [("sub", [a[0], "x0", a[1]])]
    if op == "seqz": return [("sltiu", [a[0], a[1], "1"])]
    if op == "snez": return [("sltu", [a[0], "x0", a[1]])]
    if op == "j":    return [("jal", ["x0", a[0]])]
    if op == "jr":   return [("jalr", ["x0", a[0], "0"])]
    if op == "ret":  return [("jalr", ["x0", "ra", "0"])]
    if op == "call": return [("jal", ["ra", a[0]])]
    if op == "beqz": return [("beq", [a[0], "x0", a[1]])]
    if op == "bnez": return [("bne", [a[0], "x0", a[1]])]
    if op == "blez": return [("bge", ["x0", a[0], a[1]])]
    if op == "bgez": return [("bge", [a[0], "x0", a[1]])]
    if op == "bltz": return [("blt", [a[0], "x0", a[1]])]
    if op == "bgtz": return [("blt", ["x0", a[0], a[1]])]
    if op == "bgt":  return [("blt", [a[1], a[0], a[2]])]
    if op == "ble":  return [("bge", [a[1], a[0], a[2]])]
    if op == "bgtu": return [("bltu", [a[1], a[0], a[2]])]
    if op == "bleu": return [("bgeu", [a[1], a[0], a[2]])]
    if op == "jal" and len(a) == 1:
        return [("jal", ["ra", a[0]])]
    return [(op, a)]


def parse(src):
    items, labels, pc = [], {}, 0
    segs = []
    for ln, raw in enumerate(src.splitlines(), 1):
        for seg in re.split(r"#|//", raw)[0].split(";"):
            segs.append((ln, raw, seg))
    for ln, raw, line in segs:
        line = line.strip()
        while ":" in line:
            lab, line = line.split(":", 1)
            labels[lab.strip()] = pc
            line = line.strip()
        if not line or line.startswith("."):
            continue
        parts = line.split(None, 1)
        op = parts[0].lower()
        args = [x.strip() for x in parts[1].split(",")] if len(parts) > 1 else []
        for (o, a) in expand(op, args):
            items.append((pc, o, a, ln, raw.strip()))
            pc += 4
    return items, labels


def imm_or_label(s, labels, pc, rel):
    s = s.strip()
    if s in labels:
        return labels[s] - pc if rel else labels[s]
    return num(s)


def encode(pc, op, a, labels):
    if op in R:
        f3, f7 = R[op]
        return (f7 << 25) | (reg(a[2]) << 20) | (reg(a[1]) << 15) | (f3 << 12) | (reg(a[0]) << 7) | 0x33
    if op in I_ALU:
        im = num(a[2]) & 0xFFF
        return (im << 20) | (reg(a[1]) << 15) | (I_ALU[op] << 12) | (reg(a[0]) << 7) | 0x13
    if op in SHI:
        f3, f7 = SHI[op]
        return (f7 << 25) | ((num(a[2]) & 31) << 20) | (reg(a[1]) << 15) | (f3 << 12) | (reg(a[0]) << 7) | 0x13
    if op in LOAD or op in STORE or op == "jalr":
        # forms: lw rd, off(rs1)   |  jalr rd, rs1, off  | jalr rd, off(rs1)
        if len(a) == 2:
            m = re.fullmatch(r"(-?\w*)\((\w+)\)", a[1].replace(" ", ""))
            off, base = (num(m.group(1)) if m.group(1) else 0), m.group(2)
        else:
            base, off = a[1], num(a[2])
        im = off & 0xFFF
        if op in LOAD:
            return (im << 20) | (reg(base) << 15) | (LOAD[op] << 12) | (reg(a[0]) << 7) | 0x03
        if op == "jalr":
            return (im << 20) | (reg(base) << 15) | (0 << 12) | (reg(a[0]) << 7) | 0x67
        return ((im >> 5) << 25) | (reg(a[0]) << 20) | (reg(base) << 15) | (STORE[op] << 12) | ((im & 31) << 7) | 0x23
    if op in BR:
        off = imm_or_label(a[2], labels, pc, True) & 0x1FFF
        return (((off >> 12) & 1) << 31) | (((off >> 5) & 0x3F) << 25) | (reg(a[1]) << 20) | \
               (reg(a[0]) << 15) | (BR[op] << 12) | (((off >> 1) & 0xF) << 8) | (((off >> 11) & 1) << 7) | 0x63
    if op == "lui":
        return ((num(a[1]) & 0xFFFFF) << 12) | (reg(a[0]) << 7) | 0x37
    if op == "auipc":
        return ((num(a[1]) & 0xFFFFF) << 12) | (reg(a[0]) << 7) | 0x17
    if op == "jal":
        off = imm_or_label(a[1], labels, pc, True) & 0x1FFFFF
        return (((off >> 20) & 1) << 31) | (((off >> 1) & 0x3FF) << 21) | (((off >> 11) & 1) << 20) | \
               (((off >> 12) & 0xFF) << 12) | (reg(a[0]) << 7) | 0x6F
    if op in ("ecall", "ebreak", "fence"):
        return {"ecall": 0x73, "ebreak": 0x100073, "fence": 0x0FF0000F}[op]
    raise ValueError("unknown instruction " + op)


def main():
    src = open(sys.argv[1]).read()
    items, labels = parse(src)
    out, lst = [], []
    for (pc, op, a, ln, raw) in items:
        try:
            w = encode(pc, op, a, labels)
        except Exception as e:
            sys.exit("line %d: %s  (%s)" % (ln, e, raw))
        out.append("%08x" % w)
        lst.append("%04x: %08x   %-6s %s" % (pc, w, op, ", ".join(a)))
    open(sys.argv[2], "w").write("\n".join(out) + "\n")
    if len(sys.argv) > 3:
        open(sys.argv[3], "w").write("\n".join(lst) + "\n")
    print("assembled %d instructions -> %s" % (len(out), sys.argv[2]))


if __name__ == "__main__":
    main()
