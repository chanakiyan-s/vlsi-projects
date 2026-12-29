#!/usr/bin/env python3
"""Random fully connected layers of any size: RTL against ONNX Runtime.
1. MatMulInteger (exact integer sums), bias and scaling with Python integers
2. QGemm: ONNX Runtime does everything, with float32 scaling"""
import sys
import numpy as np
import onnx
import onnxruntime as ort
from onnx import TensorProto as T, helper as h
import rtl

COUNT = int(sys.argv[1]) if len(sys.argv) > 1 else 600
rng = np.random.default_rng(2027)


def session(nodes, inputs, outputs):
    m = h.make_model(h.make_graph(nodes, "g", [h.make_tensor_value_info(n, t, s) for n, t, s in inputs],
                                  [h.make_tensor_value_info(n, t, None) for n, t in outputs]),
                     opset_imports=[h.make_opsetid("", 17), h.make_opsetid("com.microsoft", 1)], ir_version=8)
    return ort.InferenceSession(m.SerializeToString(), providers=["CPUExecutionProvider"])


F, I8, I32 = T.FLOAT, T.INT8, T.INT32
s_int = session([h.make_node("MatMulInteger", ["a", "b", "az"], ["y"])],
                [("a", I8, [None, None]), ("b", I8, [None, None]), ("az", I8, [])], [("y", I32)])
s_gemm = session([h.make_node("QGemm", ["a", "as", "az", "b", "bs", "bz", "c", "ys", "yz"], ["y"], domain="com.microsoft")],
                 [("a", I8, [None, None]), ("as", F, []), ("az", I8, []), ("b", I8, [None, None]), ("bs", F, [None]),
                  ("bz", I8, [None]), ("c", I32, [None]), ("ys", F, []), ("yz", I8, [])], [("y", I8)])


def exact(v, mult, shift, zp, lo, hi):
    out = np.empty(v.shape, np.int64)
    for (i, c), x in np.ndenumerate(v):
        p, s = int(x) * int(mult[c]), int(shift[c])
        q, r = p >> s, p & ((1 << s) - 1)
        q += (2 * r > 1 << s) or (2 * r == 1 << s and q & 1)
        out[i, c] = min(max(q + zp, lo), hi)
    return out


total = d_int = d_gemm = 0
worst = 0
for n, fast in ((8, 1), (8, 0), (16, 1)):
    exe = rtl.build(n, fast)
    prog, cases = rtl.Program(n), []
    while len(cases) < COUNT // 3:
        m, k, p = int(rng.integers(1, 65)), int(rng.integers(1, 100)), int(rng.integers(1, 70))
        kb, pb = rtl.blocks(k, n), rtl.blocks(p, n)
        if m * (kb + pb) > rtl.UB or kb * pb * n > rtl.WT:
            continue
        x = rng.integers(-128, 128, (m, k)).astype(np.int8)
        w = rng.integers(-127, 128, (k, p)).astype(np.int8)
        bias = rng.integers(-20000, 20000, p).astype(np.int32)
        zi, zo = (int(v) for v in rng.integers(-128, 128, 2))
        mult, shift = rtl.to_scale(rng.uniform(0.3, 3, p) / (5500 * np.sqrt(k)) * 60)
        relu = bool(rng.integers(2))
        lo = zo if relu else -128
        prog.matrix(0, x, pad=int(rng.integers(-128, 128)))     # padding value does not matter: weights are 0
        prog.weights(0, 0, w, bias, mult, shift, zi)
        prog.layer(0, rtl.UB - m * pb, 0, 0, m, k, p, zo, lo)
        prog.wait()
        prog.read(rtl.UB - m * pb, m, p)
        cases.append((x, w, bias, zi, zo, mult, shift, lo))
    res, _ = prog.run(exe)
    for y, (x, w, bias, zi, zo, mult, shift, lo) in zip(res, cases):
        v = s_int.run(None, {"a": x, "b": w, "az": np.array(zi, np.int8)})[0].astype(np.int64) + bias
        d_int += int((exact(v, mult, shift, zo, lo, 127) != y).sum())
        bs = (mult / 2.0 ** shift).astype(np.float32)
        g = s_gemm.run(None, {"a": x, "as": np.array(1, np.float32), "az": np.array(zi, np.int8), "b": w, "bs": bs,
                              "bz": np.zeros(len(bs), np.int8), "c": bias, "ys": np.array(1, np.float32), "yz": np.array(zo, np.int8)})[0]
        diff = np.abs(np.maximum(g.astype(int), lo) - y)
        d_gemm += int((diff != 0).sum())
        worst = max(worst, int(diff.max()))
        total += y.size
print(f"onnxruntime {ort.__version__}: {COUNT // 3 * 3} random layers, {total} output values")
print(f"MatMulInteger sums, exact scaling: {d_int} differences")
print(f"QGemm, float32 scaling:            {d_gemm} differences, largest {worst}")
raise SystemExit(d_int != 0)
