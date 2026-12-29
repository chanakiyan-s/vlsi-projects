#!/usr/bin/env python3
"""Random quantised layers: RTL against ONNX Runtime.

1. Sums from the ONNX operator ConvInteger, scaled with exact integers: must match the RTL everywhere.
2. The complete operators QLinearConv + Clip + MaxPool. They scale with 32-bit
   floats and round halves to even, so a few results may differ by one.
"""
import numpy as np
import onnxruntime as ort
from onnx import TensorProto as T, helper as oh, numpy_helper as nh
from rtl import Layer, build, job, run

rng = np.random.default_rng(2026)
ort.set_default_logger_severity(3)


def session(nodes, inits, xshape, out_type):
    g = oh.make_graph(nodes, "g", [oh.make_tensor_value_info("x", T.INT8, xshape)],
                      [oh.make_tensor_value_info("y", out_type, None)], [nh.from_array(v, k) for k, v in inits.items()])
    m = oh.make_model(g, opset_imports=[oh.make_opsetid("", 13)])
    m.ir_version = 8
    o = ort.SessionOptions()
    o.graph_optimization_level = ort.GraphOptimizationLevel.ORT_DISABLE_ALL
    return ort.InferenceSession(m.SerializeToString(), o, providers=["CPUExecutionProvider"])


def random_layer():
    pad, s2, dw, pool = rng.integers(0, 2, 4)
    dw = int(rng.random() < 0.25)
    ci = int(rng.integers(1, 33))
    co = ci if dw else int(rng.integers(1, 49))
    w, h = rng.integers(7, 25, 2)
    wt = rng.integers(-128, 128, (co, 1 if dw else ci, 3, 3))
    zi, zo = (int(v) for v in rng.integers(-128, 128, 2))
    size = 74 * 90 * np.sqrt(9 * wt.shape[1])
    mult = rng.integers(32768, 65536, co)
    shift = 16 + int(np.log2(size / 100)) + rng.integers(0, 3, co)
    bias = rng.integers(-int(size), int(size), co)
    relu = rng.random() < 0.5
    img = rng.integers(-128, 128, (h, w, ci))
    return Layer(wt, bias, mult, shift, zi, zo, zo if relu else -128, 127, int(pad), int(s2), dw, int(pool)), img


def onnx_run(L, img):
    x = img.transpose(2, 0, 1)[None].astype(np.int8)
    ci = x.shape[1]
    attr = dict(kernel_shape=[3, 3], pads=[L.pad] * 4, strides=[1 + L.stride2] * 2, group=ci if L.dw else 1)
    w8 = L.w.astype(np.int8)

    acc = session([oh.make_node("ConvInteger", ["x", "w", "zx"], ["y"], **attr)],
                  dict(w=w8, zx=np.int8(L.zi)), x.shape, T.INT32).run(None, {"x": x})[0]
    nodes = [oh.make_node("QLinearConv", ["x", "one", "zx", "w", "sw", "zw", "one", "zy", "b"], ["q"], **attr),
             oh.make_node("Clip", ["q", "lo", "hi"], ["c" if L.pool else "y"])]
    if L.pool:
        nodes.append(oh.make_node("MaxPool", ["c"], ["y"], kernel_shape=[2, 2], strides=[2, 2]))
    y = session(nodes, dict(w=w8, zx=np.int8(L.zi), one=np.float32(1), zy=np.int8(L.zo), zw=np.zeros(len(L.bias), np.int8),
                            sw=(L.mult / 2.0 ** L.shift).astype(np.float32), b=L.bias.astype(np.int32),
                            lo=np.int8(L.amin), hi=np.int8(L.amax)), x.shape, T.INT8).run(None, {"x": x})[0]
    return acc[0].astype(np.int64), y[0].astype(np.int64)


def exact(L, acc):
    m, s, b = (v[:, None, None] for v in (L.mult, L.shift, L.bias))
    y = np.clip((((acc + b) * m + (1 << (s - 1))) >> s) + L.zo, L.amin, L.amax)
    if L.pool:
        h, w = y.shape[1] // 2, y.shape[2] // 2
        y = y[:, :2*h, :2*w].reshape(-1, h, 2, w, 2).max((2, 4))
    return y


cases = [random_layer() for _ in range(600)]
res = run(build(4), [job(L, [img], gaps=i % 2) for i, (L, img) in enumerate(cases)])
n = bad = off = worst = 0
modes = set()
for (L, img), (got, _) in zip(cases, res):
    acc, y = onnx_run(L, img)
    e = exact(L, acc)
    got = got.reshape(e.shape[1], e.shape[2], e.shape[0]).transpose(2, 0, 1)
    n += e.size
    bad += int((got != e).sum())
    off += int((got != y).sum())
    worst = max(worst, int(abs(got - y).max()))
    modes.add((L.pad, L.stride2, L.dw, L.pool))
print(f"onnxruntime {ort.__version__}: {len(cases)} random layers in {len(modes)} of 16 modes, {n} output values")
print(f"ConvInteger sums, exact scaling:   {bad} differences")
print(f"QLinearConv + Clip + MaxPool:      {off} differences ({100*off/n:.4f}%), largest {worst}")
raise SystemExit(bad != 0 or worst > 1)
