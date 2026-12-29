"""tools/font.txt -> rtl/font_rom.v. Row 0 of each 8x8 character is empty, rows 1 to 7 hold the letter."""
rows = []
for code, line in enumerate(open("tools/font.txt")):
    ch, *r = line.split()
    bits = "".join(r).replace("#", "1").replace(".", "0")
    assert len(bits) == 35
    rows.append(f"        5'd{code:<2}: g = 35'b{'_'.join(bits[i:i+5] for i in range(0, 35, 5))};   // {ch.replace('_', 'space')}")
open("rtl/font_rom.v", "w").write("""`timescale 1ns/1ps
// Made by tools/make_font.py from tools/font.txt. Change the font there.
module font_rom (
    input  wire [4:0] glyph,
    input  wire [2:0] row,             // 0 = empty row, 1 to 7 = the letter from top to bottom
    output reg  [4:0] dots             // bit 4 = left
);
    reg [34:0] g;
    always @* case (glyph)
""" + "\n".join(rows) + """
        default: g = 35'd0;
    endcase
    always @* case (row)
        3'd1: dots = g[34:30];
        3'd2: dots = g[29:25];
        3'd3: dots = g[24:20];
        3'd4: dots = g[19:15];
        3'd5: dots = g[14:10];
        3'd6: dots = g[9:5];
        3'd7: dots = g[4:0];
        default: dots = 5'd0;
    endcase
endmodule
""")

# the same letters for the testbench, indexed by ASCII code
mem = ["0" * 35] * 128
for line in open("tools/font.txt"):
    ch, *r = line.split()
    mem[ord(ch.replace("_", " "))] = "".join(r).replace("#", "1").replace(".", "0")
open("tb/font.mem", "w").write("\n".join(mem) + "\n")
