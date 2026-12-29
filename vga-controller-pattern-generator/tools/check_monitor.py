"""A virtual monitor. It gets only the signals on the cable, finds the picture from
the sync pulses, and checks
  1. all timing numbers against the VESA reference in edid-decode,
  2. every pixel against a numpy model that never saw the RTL.
Also draws docs/screens.png."""
import os
import subprocess
import sys
import tempfile

import numpy as np
from PIL import Image, ImageDraw

sys.path.insert(0, os.path.dirname(__file__))
from vesa_modes import MODES, reference

NAMES = ["solid", "bars", "ramps", "checker", "fine", "grid", "box", "rings", "noise", "stream"]
COLOR = 0x2060C0
BOX, STEP = 64, 4
bad = 0


def fail(msg):
    global bad
    bad += 1
    print("  [ERR]", msg)


def font():
    f = {}
    for line in open("tools/font.txt"):
        ch, *r = line.split()
        f[ch.replace("_", " ")] = np.array([[c == "#" for c in row] for row in r])
    return f


def prbs23(n):
    """b[i] = b[i-23] ^ b[i-18], also true for lags 23*2^k and 18*2^k, which allows long numpy steps"""
    b = np.ones(23 + n, np.uint8)
    pos, k = 23, 0
    while pos < len(b):
        while 23 * 2**(k + 1) <= pos:
            k += 1
        m = min(18 * 2**k, len(b) - pos)
        b[pos:pos+m] = b[pos-23*2**k:pos-23*2**k+m] ^ b[pos-18*2**k:pos-18*2**k+m]
        pos += m
    return b[23:]


def bounce(f, room):
    p, d = 0, STEP
    for _ in range(f):
        p += d
        if p >= room:
            p, d = room, -STEP
        elif p <= 0:
            p, d = 0, STEP
    return p


def model(w, h, pat, frame, img):
    y, x = np.mgrid[0:h, 0:w]
    col = np.array([COLOR >> 16, COLOR >> 8 & 255, COLOR & 255], np.uint8)
    out = np.zeros((h, w, 3), np.uint8)
    if pat == 0:
        out[:] = col
    elif pat == 1:
        table = np.array([[1,1,1],[1,1,0],[0,1,1],[0,1,0],[1,0,1],[1,0,0],[0,0,1],[0,0,0]], np.uint8) * 255
        out = table[x // (w // 8)]
    elif pat == 2:
        g, s = (x * 256 // w).astype(np.uint8), y // (h // 4)
        for c in range(3):
            out[..., c] = np.where((s == 0) | (s == c + 1), g, 0)
    elif pat == 3:
        out = np.where(((x // 32 + y // 32) & 1)[..., None] == 1, col, 255).astype(np.uint8)
    elif pat == 4:
        out[(x + y) % 2 == 1] = 255
    elif pat == 5:
        out[(x % 32 == 0) | (y % 32 == 0)] = 0x60
        out[:, w // 2] = out[h // 2, :] = [255, 0, 0]
        out[0] = out[-1] = 255
        out[:, 0] = out[:, -1] = 255
    elif pat == 6:
        out[:] = col
        bx, by = bounce(frame, w - BOX), bounce(frame, h - BOX)
        out[by:by+BOX, bx:bx+BOX] = 255
    elif pat == 7:
        cx, cy = w // 2, h // 2
        p = ((x - cx)**2 + (y - cy)**2 - cx*cx - cy*cy + 32 * frame) % 4096
        out[:] = (np.minimum(p, 4095 - p) // 8)[..., None]
    elif pat == 8:
        out = np.packbits(prbs23(24 * w * h)).reshape(h, w, 3)
    else:
        out = img.copy()
    return out


def add_text(out, mode_name, pat, frame, glyphs):
    text = f" {mode_name:<12} P{pat:02d} F{frame:04d} "
    assert len(text) == 24
    out[16:32, 16:400] = 0
    for i, ch in enumerate(text):
        g = np.kron(glyphs[ch], np.ones((2, 2), bool))      # 14 rows x 10 columns
        cell = out[18:32, 18 + 16*i:28 + 16*i]
        cell[g] = 255


def capture(mode, pat, osd, t, frames, img):
    total = t["h"][3] * t["v"][3]
    with tempfile.NamedTemporaryFile() as f:
        args = [os.environ.get("CAP", "obj_dir/cap/Vvga_controller"), mode, pat, osd, f"{COLOR:06x}", (frames - 1) * total, 2 * total + 10]
        if pat == 9:
            f.write(img.tobytes()); f.flush()
            args += [f.name, t["h"][0]]
        r = subprocess.run([str(a) for a in args], capture_output=True)
    if r.returncode:
        fail(r.stderr.decode())
    return np.frombuffer(r.stdout, np.uint32)


def edges(level):
    return np.flatnonzero(level[1:] & ~level[:-1]) + 1


def monitor(s, t):
    """returns the measured timing, and the picture that follows the first vsync"""
    hs, vs, de = (s >> 24 & 1).astype(bool), (s >> 25 & 1).astype(bool), (s >> 26 & 1).astype(bool)
    hp, vp = hs.mean() < 0.5, vs.mean() < 0.5               # sync is the rarer level
    hs, vs = (hs if hp else ~hs), (vs if vp else ~vs)
    he, ve = edges(hs), edges(vs)
    ht, hw = np.diff(he), edges(~hs)
    hw = hw[hw > he[0]][0] - he[0]
    vt = (ve[1] - ve[0])
    vw = edges(~vs)
    vw = vw[vw > ve[0]][0] - ve[0]
    first = np.flatnonzero(de[ve[0]:])[0] + ve[0]           # de is used for measuring only
    m = dict(htot=set(ht.tolist()), hsync=int(hw), vtot=int(vt), vsync=int(vw), hp=bool(hp), vp=bool(vp),
             aligned=ve[0] in he, vs_to_picture=int(first - ve[0]))
    (ha, hss, hse, hto), (va, vss, vse, vto) = t["h"], t["v"]
    start = ve[0] + (vto - vss + 1) * hto - hss             # where VESA says the picture starts
    idx = start + np.arange(va)[:, None] * hto + np.arange(ha)[None, :]
    pic = s[idx]
    one = s[ve[0]:ve[1]]
    mask = np.ones(len(one), bool)
    ii = idx - ve[0]
    mask[ii.ravel()] = False
    if (one[mask] & 0x4FFFFFF).any():
        fail("colour or de in blanking")
    if not (pic >> 26 & 1).all():
        fail("de low inside the picture")
    want = dict(htot={hto}, hsync=hse - hss, vtot=vto * hto, vsync=(vse - vss) * hto, hp=t["hp"], vp=t["vp"],
                aligned=True, vs_to_picture=int(start - ve[0]))
    if m != want:
        fail(f"timing measured {m}, reference {want}")
    rgb = np.stack([pic >> 16 & 255, pic >> 8 & 255, pic & 255], -1).astype(np.uint8)
    return m, rgb


def test_image(w, h):
    y, x = np.mgrid[0:h, 0:w]
    a = np.stack([127 + 127*np.sin(x/w*9 + y/h*3), 127 + 127*np.sin(y/h*7 - x/w*4), 127 + 127*np.cos((x/w - .5)*(y/h - .5)*40)], -1)
    im = Image.fromarray(a.astype(np.uint8))
    ImageDraw.Draw(im).ellipse([w*.35, h*.25, w*.65, h*.75], outline=(255, 255, 255), width=max(2, h//60))
    return np.array(im)


def main():
    glyphs, ref, shots, pixels, pictures = font(), reference(), {}, 0, 0
    print("mode          clock    line     frame    hsync  vsync  polarity  refresh")
    for mode, t in enumerate(ref):
        w, h = MODES[mode]
        name = f"{w}X{h}@60"
        img = test_image(w, h)
        for pat in range(10):
            frames = 38 if mode == 0 and pat in (6, 7) else 1 + pat % 3
            osd = pat % 2 if mode else 1 if pat in (1, 7) else 0
            s = capture(mode, pat, osd, t, frames, img)
            m, rgb = monitor(s, t)
            want = model(w, h, pat, frames, img)
            if osd:
                add_text(want, name, pat, frames, glyphs)
            diff = int((rgb != want).any(-1).sum())
            if diff:
                fail(f"{name} {NAMES[pat]}: {diff} wrong pixels")
            pixels += w * h; pictures += 1
            if mode == 0:
                shots[pat] = rgb
        lines = m["vtot"] // max(m["htot"])
        print(f"{name:<13}{t['clk']:7.3f}  {max(m['htot']):5d}  {lines:6d} l  {m['hsync']:5d}  {m['vsync']//max(m['htot']):3d} l"
              f"   h{'+' if m['hp'] else '-'} v{'+' if m['vp'] else '-'}   {t['clk']*1e6/m['vtot']:6.3f} Hz")
    print(f"{pictures} pictures, {pixels:,} pixels compared, {bad} problems")
    sheet = Image.new("RGB", (5 * 330 + 10, 2 * 275 + 5), "white")
    d = ImageDraw.Draw(sheet)
    for p, a in shots.items():
        px, py = 10 + 330 * (p % 5), 5 + 275 * (p // 5)
        im = Image.fromarray(a[:30, :40] if p == 4 else a)
        sheet.paste(im.resize((320, 240), Image.NEAREST if p == 4 else Image.LANCZOS), (px, py + 20))
        d.text((px, py), f"{p}  {NAMES[p]}" + ("  (8x zoom of the top left corner)" if p == 4 else ""), fill="black", font_size=15)
    if "--no-image" not in sys.argv:
        sheet.save("docs/screens.png", optimize=True)
    print("MONITOR CHECK PASSED" if bad == 0 else "MONITOR CHECK FAILED")
    sys.exit(bad != 0)


main()
