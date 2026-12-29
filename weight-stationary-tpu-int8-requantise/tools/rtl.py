"""A small "compiler" and driver: numpy matrices in, RTL results out (Verilator)."""
import glob
import os
import subprocess
import numpy as np

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
UB, WT, MAXM = 256, 512, 64         # memory sizes in tb_files.v


def build(n=8, fast=1):
    d = f"{ROOT}/obj_dir/files_{n}_{fast}"
    os.makedirs(d, exist_ok=True)
    subprocess.run(["verilator", "--binary", "--timing", "-j", "2", f"-DN={n}", f"-DFAST={fast}", "-Wno-fatal",
                    "-Wno-lint", "-Wno-style", "-Wno-TIMESCALEMOD", "-Wno-WAITCONST", "--top-module", "tb_files", "--Mdir", d,
                    *sorted(glob.glob(f"{ROOT}/rtl/*.v")), f"{ROOT}/tb/tb_files.v"], check=True, capture_output=True)
    return f"{d}/Vtb_files"


def blocks(x, n):
    return (x + n - 1) // n


def to_scale(s):
    """real scale -> 16-bit integer and shift, s ~ mult / 2^shift"""
    m, e = np.frexp(np.asarray(s, dtype=np.float64))    # 0.5 <= m < 1
    mult = np.round(m * 65536).astype(np.int64)
    over = mult == 65536
    mult = np.where(over, 32768, mult)
    return mult, 16 - (e + over)


class Program:
    def __init__(self, n):
        self.n, self.lines, self.reads = n, [], []

    def words(self, op, addr, rows):                    # rows: (count, n) int8
        for i, row in enumerate(np.asarray(rows).astype(np.int8)):
            self.lines.append(f"{op} {addr + i} {row.view(np.uint8)[::-1].tobytes().hex()}")

    def matrix(self, addr, x, pad=0):
        """Write activations (m rows, k columns): block after block of n columns, m words each."""
        m, k = x.shape
        full = np.full((m, blocks(k, self.n) * self.n), pad, np.int8)
        full[:, :k] = x
        self.words(0, addr, full.reshape(m, -1, self.n).transpose(1, 0, 2).reshape(-1, self.n))

    def weights(self, wt, q, w, bias, mult, shift, zp_in):
        """Tiles in the order the hardware reads them. The input zero point is folded into the bias:
        sum((x - zp) * w) = sum(x * w) - zp * sum(w), so the array never sees the zero point."""
        k, p = w.shape
        n = self.n
        full = np.zeros((blocks(k, n) * n, blocks(p, n) * n), np.int64)
        full[:k, :p] = w
        tiles = full.reshape(-1, n, full.shape[1] // n, n).transpose(2, 0, 1, 3)    # p block, k block, row, column
        self.words(1, wt, tiles.reshape(-1, n))
        folded = np.asarray(bias, np.int64) - zp_in * w.astype(np.int64).sum(0)
        for c in range(p):
            v = int(shift[c]) << 48 | int(mult[c]) << 32 | (int(folded[c]) & 0xFFFFFFFF)
            self.lines.append(f"2 {q + c // n} {c % n} {v:x}")

    def layer(self, src, dst, wt, q, m, k, p, zp_out, lo=-128, hi=127):
        self.lines.append(f"3 {src} {dst} {wt} {q} {m} {blocks(k, self.n)} {blocks(p, self.n)} "
                          + " ".join(str(int(v) & 0xFF) for v in (zp_out, lo, hi)))

    def wait(self):
        self.lines.append("4")

    def read(self, addr, m, p):
        self.lines.append(f"5 {addr} {m * blocks(p, self.n)}")
        self.reads.append((m, p))

    def run(self, exe, tag="prog"):
        path = f"{ROOT}/obj_dir/{tag}.txt"
        open(path, "w").write("\n".join(self.lines) + "\n")
        out = subprocess.run([exe, f"+prog={path}"], check=True, capture_output=True, text=True).stdout.split("\n")
        assert "REFUSED" not in out
        clocks = [int(s.split()[1]) for s in out if s.startswith("clocks")]
        words = [s for s in out if len(s) == 2 * self.n and " " not in s]
        data = np.array([np.frombuffer(bytes.fromhex(s), np.int8)[::-1] for s in words])
        res = []
        for m, p in self.reads:
            b = blocks(p, self.n)
            res.append(data[:m * b].reshape(b, m, self.n).transpose(1, 0, 2).reshape(m, -1)[:, :p])
            data = data[m * b:]
        assert len(data) == 0
        return res, clocks
