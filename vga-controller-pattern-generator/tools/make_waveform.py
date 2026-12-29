"""docs/waveform.png: two parts of sim/vga.vcd. Top: the first pixels after reset.
Bottom: the lines in which vsync starts and ends together with hsync."""
import subprocess
import tempfile
from PIL import Image

T0 = 35                                   # ns, clock edge that starts frame 0
LINE = 800 * 10
SIG = "clk rst_n cfg_busy u_timing.frame_end u_timing.h u_timing.v u_timing.hde vga_de frame_start vga_hs vga_vs vga_r vga_g vga_b".split()
parts = [(0, 160, SIG), (T0 + 487.9 * LINE, T0 + 492.3 * LINE, "u_timing.v u_timing.y u_timing.vde vga_de vga_hs vga_vs".split())]
ims = []
for a, b, sig in parts:
    with tempfile.NamedTemporaryFile(suffix=".png") as f:
        subprocess.run(["python3", "tools/vcd2png.py", "sim/vga.vcd", f.name, str(a), str(b)] + sig, check=True)
        ims.append(Image.open(f.name).convert("RGB").copy())
out = Image.new("RGB", (max(i.width for i in ims), sum(i.height for i in ims)), "white")
y = 0
for i in ims:
    out.paste(i, (0, y)); y += i.height
out.save("docs/waveform.png", optimize=True)
