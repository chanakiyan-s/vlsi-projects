#!/usr/bin/env python3
"""
Second opinion: the same random commands go to the PLIC of QEMU's RISC-V "virt" machine
and to this design. Usage: make qemu   (needs qemu-system-riscv32)

This script talks to QEMU over its qtest interface: bus reads and writes, interrupt lines, and
the interrupt inputs of the hart. It writes the commands with QEMU's answers to sim/qemu_vec.txt.
tb/tb_qemu.v then plays them to the design. The CPU in QEMU stays stopped (-S).

QEMU's model has no gateway like the specification, so the commands stay where both must agree:
a line pulse is one request, there is no pulse while a request of this source already waits, the threshold
is 0 at a claim, only enabled sources are completed, and a threshold write follows each enable write. The last part shows where QEMU differs.
"""
import random, re, subprocess, sys

n = int(sys.argv[1]) if len(sys.argv) > 1 else 12000
NSRC, BASE = 95, 0x0C000000
random.seed(2026)
def start():
    global q
    q = subprocess.Popen("qemu-system-riscv32 -machine virt -bios none -S -display none -monitor none -serial none "
                         "-qtest stdio -qtest-log /dev/null".split(), stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                         stderr=subprocess.DEVNULL, text=True)
    cmd("irq_intercept_in /machine/soc0/harts[0]")
eip = [0, 0]                                   # machine (IRQ 11) and supervisor (IRQ 9) mode of hart 0

def cmd(s):
    q.stdin.write(s + "\n"); q.stdin.flush()
    while True:
        line = q.stdout.readline()
        if not line: sys.exit("QEMU ended")
        m = re.match(r"IRQ (raise|lower) (\d+)", line)
        if m:
            if m[2] in ("11", "9"): eip[m[2] == "9"] = int(m[1] == "raise")
        elif line.startswith("OK"):
            f = line.split(); return int(f[1], 16) if len(f) > 1 else 0
        else: sys.exit("QEMU: " + line)

out = open("sim/qemu_vec.txt", "w")
cnt = dict(write=0, read=0, pulse=0, claim=0, complete=0)
def check(): out.write(f"3 0 {eip[0] | eip[1] << 1:x} 0\n")
def write(a, d, kind="write", look=True):
    cmd(f"writel {BASE + a:#x} {d:#x}"); out.write(f"0 {a:x} {d:x} 0\n"); cnt[kind] += 1
    if look: check()
def read(a, mask=0xFFFFFFFF, kind="read"):
    d = cmd(f"readl {BASE + a:#x}") & mask; out.write(f"1 {a:x} {d:x} {mask:x}\n"); cnt[kind] += 1; check(); return d
def pulse(s):
    cmd(f"set_irq_in /machine/unattached/device[2] unnamed-gpio-in {s} 1"); out.write(f"2 {s:x} 0 0\n"); cnt["pulse"] += 1; check()

start()
en = [[0, 0, 0], [0, 0, 0]]; thr = [0, 0]
asked, service, again = set(), {}, set()       # requested; in service -> context; next request waits
for s in range(1, NSRC + 1): write(4 * s, random.randrange(8))
for c in range(2):
    for w in range(3):
        en[c][w] = random.getrandbits(32) | random.getrandbits(32)
        if w == 0: en[c][w] &= ~1
        write(0x2000 + 0x80 * c + 4 * w, en[c][w])
for _ in range(n):
    c, s, r = random.randrange(2), random.randint(1, NSRC), random.random()
    if r < 0.35:
        if s not in asked and s not in service: asked.add(s); pulse(s)
        elif s in service and s not in again: again.add(s); pulse(s)
    elif r < 0.55:
        if thr[c]: write(0x200000 + 0x1000 * c, 0)
        i = read(0x200004 + 0x1000 * c, kind="claim")
        if i: asked.discard(i); service[i] = c
        if thr[c]: write(0x200000 + 0x1000 * c, thr[c])
    elif r < 0.78:
        if service:
            i = random.choice(sorted(service)); c = service[i] if random.random() < 0.8 else c
            if en[c][i // 32] >> i % 32 & 1:
                write(0x200004 + 0x1000 * c, i, "complete"); del service[i]
                if i in again: again.discard(i); asked.add(i)
    elif r < 0.83: write(4 * s, random.randrange(8))
    elif r < 0.88:
        en[c][s // 32] ^= 1 << s % 32; write(0x2000 + 0x80 * c + s // 32 * 4, en[c][s // 32], look=False)
        write(0x200000 + 0x1000 * c, thr[c])   # QEMU updates its interrupt outputs only now
    elif r < 0.92: thr[c] = random.choice([0, 0, 1, 3, 5, 7]); write(0x200000 + 0x1000 * c, thr[c])
    elif r < 0.96:                             # QEMU shows a waiting request as pending already in service
        w = s // 32; read(0x1000 + 4 * w, 0xFFFFFFFF & ~sum(1 << i % 32 for i in again if i // 32 == w))
    elif r < 0.98: read(4 * s)
    else: read(0x2000 + 0x80 * c + s // 32 * 4)
out.close(); q.kill()
ver = subprocess.run(["qemu-system-riscv32", "--version"], capture_output=True, text=True).stdout.split()[3]
print(f"QEMU {ver}: " + ", ".join(f"{v} {k}s" for k, v in cnt.items()) + f"")

# Where QEMU differs from this design (source 3, priority 5, hart 0 machine mode)
def fresh():
    eip[:] = [0, 0]; start(); cmd(f"writel {BASE + 12:#x} 5"); cmd(f"writel {BASE + 0x2000:#x} 8")
def line(v): cmd(f"set_irq_in /machine/unattached/device[2] unnamed-gpio-in 3 {v}")
def rd(a): return cmd(f"readl {BASE + a:#x}")
def wr(a, d): cmd(f"writel {BASE + a:#x} {d}")
def show(what, spec, got):
    q.kill(); print(f"  {what}: this design {spec}, QEMU {got}{'' if spec != got else ' (same)'}")
fresh(); wr(0x200000, 7); line(1); show("claim with priority 5 and threshold 7", 3, rd(0x200004))
fresh(); wr(0x2000, 0); line(1); wr(0x2000, 8)
show("interrupt output after enabling a pending source", 1, eip[0])
fresh(); line(1); line(0);         show("pending bits after the line rose and fell", 8, rd(0x1000))
fresh(); line(1); rd(0x200004); wr(0x2000, 0); wr(0x200004, 3); wr(0x2000, 8); line(1)
show("claim after a completion that came while the source was disabled", 0, rd(0x200004))
