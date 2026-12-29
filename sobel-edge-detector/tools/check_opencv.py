#!/usr/bin/env python3
"""Compare the RTL with OpenCV's Sobel filter and draw docs/edges.png.

Needs: pip install opencv-python-headless numpy matplotlib
OpenCV computes Gx and Gy. Strength, saturation, threshold and direction are
then computed with numpy, the direction from arctan2.
"""
import subprocess
import tempfile
import os
import sys
import cv2
import numpy as np


def scene(w, h):
    """A test picture made here: chip package, pins, circle, text and shading."""
    y, x = np.mgrid[0:h, 0:w]
    im = (60 + 70 * x / w + 30 * y / h).astype(np.uint8)
    for i in range(8):
        cx = int(w * (0.14 + 0.06 * i))
        cv2.rectangle(im, (cx, int(h * .17)), (cx + w // 50, int(h * .83)), 205, -1)
    cv2.rectangle(im, (int(w * .1), int(h * .27)), (int(w * .62), int(h * .73)), 35, -1)
    cv2.circle(im, (int(w * .145), int(h * .36)), max(1, h // 34), 90, -1, cv2.LINE_AA)
    cv2.putText(im, "VLSI", (int(w * .19), int(h * .57)), cv2.FONT_HERSHEY_SIMPLEX, h / 130, 225, max(1, h // 60), cv2.LINE_AA)
    cv2.circle(im, (int(w * .82), int(h * .32)), h // 6, 215, -1, cv2.LINE_AA)
    cv2.circle(im, (int(w * .82), int(h * .32)), h // 11, 45, -1, cv2.LINE_AA)
    pts = np.array([[w * .72, h * .9], [w * .82, h * .58], [w * .94, h * .84]], np.int32)
    cv2.fillPoly(im, [pts], 165, cv2.LINE_AA)
    return im


def rtl(im, thr, sh, l1, d):
    h, w = im.shape
    a, b = os.path.join(d, "in.hex"), os.path.join(d, "out.txt")
    np.savetxt(a, im.reshape(-1), fmt="%02x")
    out = subprocess.run(["vvp", "sim/tb_image.vvp", f"+W={w}", f"+H={h}", f"+IN={a}", f"+OUT={b}",
                          f"+THR={thr}", f"+SHIFT={sh}", f"+L1={l1}"], capture_output=True, text=True).stdout
    if "TIMEOUT" in out:
        sys.exit("RTL simulation timed out")
    r = np.loadtxt(b, dtype=int)
    return [r[:, i].reshape(h, w) for i in range(3)]


def expected(im, thr, sh, l1):
    gx = cv2.Sobel(im, cv2.CV_16S, 1, 0, ksize=3, borderType=cv2.BORDER_REPLICATE).astype(int)
    gy = cv2.Sobel(im, cv2.CV_16S, 0, 1, ksize=3, borderType=cv2.BORDER_REPLICATE).astype(int)
    ax, ay = abs(gx), abs(gy)
    a, b = np.maximum(ax, ay), np.minimum(ax, ay)
    s = ax + ay if l1 else np.maximum(a, a - a // 8 + b // 2)
    ang = np.degrees(np.arctan2(gy, gx)) % 180
    return np.minimum(255, s >> sh), np.floor((ang + 22.5) / 45).astype(int) % 4, (s >= thr).astype(int), ang


def main():
    rng = np.random.default_rng(1)
    total = bad = edge_cases = 0
    with tempfile.TemporaryDirectory() as d:
        jobs = [("drawn scene", scene(320, 240)), ("drawn scene", scene(640, 360)),
                ("noise", rng.integers(0, 256, (120, 200), dtype=np.uint8)),
                ("scene + noise", np.clip(scene(333, 77) + rng.normal(0, 12, (77, 333)), 0, 255).astype(np.uint8)),
                ("one line", rng.integers(0, 256, (1, 640), dtype=np.uint8)),
                ("one column", rng.integers(0, 256, (200, 1), dtype=np.uint8))]
        for name, im in jobs:
            for l1 in (0, 1):
                thr, sh = 160, l1 + 1
                data, dr, ed = rtl(im, thr, sh, l1, d)
                xd, xr, xe, ang = expected(im, thr, sh, l1)
                # the hardware uses 53/128 for tan(22.5 deg): right to 0.01 degree
                near = np.abs((ang + 22.5) % 45 - 22.5) > 22.49
                n = np.sum(data != xd) + np.sum(ed != xe) + np.sum((dr != xr) & ~near)
                total += im.size
                bad += n
                edge_cases += np.sum((dr != xr) & near)
                print(f"{name:14s} {im.shape[1]:3d} x {im.shape[0]:3d}, l1={l1}: {im.size:6d} pixels, {n} differences")
        im = jobs[0][1]
        draw(im, *rtl(im, 160, 1, 0, d))
    print(f"{total} pixels compared with OpenCV, {bad} differences "
          f"({edge_cases} directions on a sector limit skipped)")
    sys.exit(1 if bad else 0)


def draw(im, data, dr, ed):
    import matplotlib
    matplotlib.use("Agg")
    import matplotlib.pyplot as plt
    col = np.array([[230, 75, 60], [250, 190, 40], [60, 140, 230], [70, 190, 110]], np.uint8)
    rgb = col[dr] * ed[..., None].astype(np.uint8)
    fig, ax = plt.subplots(2, 2, figsize=(9.6, 7.6))
    for a, p, t in zip(ax.flat, (im, data, ed, rgb),
                       ("Input, 320 x 240", "m_data: edge strength", "m_edge: strength >= 160", "m_dir on edge pixels")):
        a.imshow(p, cmap="gray", interpolation="nearest")
        a.set_title(t, fontsize=11)
        a.axis("off")
    for i, t in enumerate(("0 left-right", "1 lower right", "2 up-down", "3 upper right")):
        ax[1, 1].text(0.01 + 0.25 * i, -0.05, t, color=col[i] / 255, transform=ax[1, 1].transAxes, fontsize=9, weight="bold")
    plt.tight_layout()
    plt.savefig("docs/edges.png", dpi=110)


if __name__ == "__main__":
    main()
