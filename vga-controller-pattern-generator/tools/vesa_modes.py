"""Reference timings from edid-decode (the Linux tool that prints what a monitor
supports). We build a small EDID that announces our seven modes and let the tool
print the complete timing of each. Nothing here comes from the RTL."""
import re
import subprocess

# order = cfg_mode
MODES = [(640, 480), (800, 600), (1024, 768), (1280, 720), (1280, 1024), (1440, 900), (1920, 1080)]


def make_edid():
    e = bytearray(128)
    e[0:8] = b"\x00\xff\xff\xff\xff\xff\xff\x00"
    e[8:10] = b"\x0c\x18"                      # any manufacturer code
    e[17], e[18], e[19] = 36, 1, 4             # year, EDID 1.4
    e[20], e[23], e[24] = 0x80, 120, 0x02
    e[35] = 0x20 | 0x01                        # 640x480@60, 800x600@60
    e[36] = 0x08                               # 1024x768@60
    std = [(1280, 0xC0), (1280, 0x80), (1440, 0x00), (1920, 0xC0)]   # 16:9, 5:4, 16:10, 16:9 at 60 Hz
    for i in range(8):
        e[38 + 2*i:40 + 2*i] = bytes([std[i][0] // 8 - 31, std[i][1]]) if i < len(std) else b"\x01\x01"
    for d in range(4):
        e[54 + 18*d:72 + 18*d] = bytes([0, 0, 0, 0x10] + [0]*14)
    e[127] = -sum(e[:127]) & 255
    return bytes(e)


def reference():
    """list of dicts: clock in MHz, h and v = [active, sync start, sync end, total], polarities.
    VESA lists a black border (8 pixels in 640x480) apart from the porches. A picture
    without a border simply has longer porches, so it is added to both."""
    out = subprocess.run(["edid-decode", "-s", "-L", "-"], input=make_edid(), capture_output=True).stdout.decode()
    ref = {}
    for blk in re.split(r"\n(?=\s+(?:DMT|VIC)[^\n]*Hz)", out):
        m = re.match(r"\s+(?:DMT|VIC)[^\n]*?(\d+)x(\d+)\s+[\d.]+ Hz.*?([\d.]+) MHz", blk)
        if not m:
            continue
        t = dict(clk=float(m.group(3)))
        for k, active in (("H", int(m.group(1))), ("V", int(m.group(2)))):
            f, s, b, p = re.search(k + r"front\s+(\d+) " + k + r"sync\s+(\d+) " + k + r"back\s+(\d+) " + k + r"pol (\w)", blk).groups()
            border = re.search(k + r"border (\d+)", blk)
            border = int(border.group(1)) if border else 0
            start = active + border + int(f)
            t[k.lower()] = [active, start, start + int(s), start + int(s) + int(b) + border]
            t[k.lower() + "p"] = p == "P"
        ref[(int(m.group(1)), int(m.group(2)))] = t
    return [ref[m] for m in MODES]


if __name__ == "__main__":
    for m in reference():
        print(m)
