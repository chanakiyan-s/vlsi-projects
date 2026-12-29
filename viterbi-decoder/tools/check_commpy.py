#!/usr/bin/env python3
"""Compare the RTL decoder with an independent open-source one (scikit-commpy).

usage: check_commpy.py <harness> <work_dir> [frames]
Noisy frames at rate 1/2 and 3/4 go through both decoders. Both must find a
message with the same path cost. The bits may differ only when two messages fit
the received values equally well (a tie).
"""
import subprocess, sys, warnings
import numpy as np
warnings.filterwarnings("ignore")
from commpy.channelcoding.convcode import Trellis, conv_encode, viterbi_decode

harness, work = sys.argv[1], sys.argv[2]
count = int(sys.argv[3]) if len(sys.argv) > 3 else 300
rng = np.random.default_rng(7)
# commpy writes generators with the oldest bit first, so 133 and 171 are reversed
trellis = Trellis(np.array([6]), np.array([[0o155, 0o117]]))
PAT = {"1/2": ("1", "1"), "3/4": ("110", "101")}


def encode(u):
    a = np.convolve(u, [1, 0, 1, 1, 0, 1, 1])[: len(u)] % 2
    b = np.convolve(u, [1, 1, 1, 1, 0, 0, 1])[: len(u)] % 2
    return np.stack([a, b], 1)


frames = []
for i in range(count):
    pa, pb = PAT["1/2" if i % 2 else "3/4"]
    n = int(rng.integers(10, 60))
    u = np.concatenate([rng.integers(0, 2, n), np.zeros(6, int)])
    c = encode(u)
    assert (conv_encode(u, trellis, "cont") == c.reshape(-1)).all(), "encoders differ"
    y = (2 * c - 1) + rng.normal(0, 0.95 if i % 2 else 0.7, c.shape)
    q = np.clip(np.floor(y / 0.5) + 4, 0, 7).astype(int)
    er = np.array([[pa[t % len(pa)] == "0", pb[t % len(pb)] == "0"] for t in range(len(u))])
    frames.append((u, q, er))

with open(f"{work}/soft.txt", "w") as f:
    print(len(frames), file=f)
    for u, q, er in frames:
        print(len(u), file=f)
        for (a, b), (ea, eb) in zip(q, er):
            print(a, b, int(ea) + 2 * int(eb), file=f)
subprocess.run([harness, "file", f"{work}/soft.txt", f"{work}/bits.txt"], check=True)
rtl = [np.array([int(x) for x in l.strip()]) for l in open(f"{work}/bits.txt")]


def cost(u, q, er):
    c = encode(u)
    return int((np.where(c == 1, 7 - q, q) * ~er).sum())


same = ties = bad = wrong = bits = 0
for (u, q, er), r in zip(frames, rtl):
    r = np.concatenate([r, np.zeros(6, int)])
    # commpy works with squared distance to -1/+1, which ranks paths the same
    # way as the RTL's cost. An erased value is 0. The end of the frame is
    # made certain by adding many strong zeros after it.
    v = np.where(er, 0.0, (q - 3.5) / 3.5)
    v = np.concatenate([v.reshape(-1), -np.ones(2 * 80) * 50])
    m = viterbi_decode(v, trellis, tb_depth=len(v) // 2, decoding_type="unquantized")
    m = m[: len(u)].astype(int)
    bits += len(u) - 6
    wrong += int((r != u).sum())
    if (m == r).all():
        same += 1
    elif cost(m, q, er) == cost(r, q, er):
        ties += 1
    else:
        bad += 1
print(f"{len(frames)} frames, {bits} bits, {wrong} bit errors left by the noise")
print(f"identical: {same}, different bits with equal cost (tie): {ties}, mismatches: {bad}")
sys.exit(bad != 0 or len(rtl) != len(frames))
