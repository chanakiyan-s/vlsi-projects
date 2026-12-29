`timescale 1ns/1ps
// =============================================================================
// Formal proof of vga_timing for ALL legal timings, not only the seven modes.
//   The settings are free variables and may change to any other legal timing at
//   the end of any frame. Each output must equal a closed formula of the
//   position. The proof is by induction, so it holds for any run time.
// =============================================================================
module formal_timing #(parameter W = 12) (
    input wire clk, input wire pix_ce, input wire [8*W-1:0] next
);
`ifdef BASE
    wire [8*W-1:0] cfg = {12'd640, 12'd656, 12'd752, 12'd800, 12'd480, 12'd490, 12'd492, 12'd525};
    wire rst_n = 1'b0;
`else
    reg  [8*W-1:0] cfg;                // unknown start value
    always @(posedge clk) if (pix_ce && frame_end) cfg <= next;
    wire rst_n = 1'b1;
`endif
    wire [W-1:0] hact, hss, hse, htot, vact, vss, vse, vtot;
    assign {hact, hss, hse, htot, vact, vss, vse, vtot} = cfg;
    wire [W-1:0] h, v, x, y;
    wire hde, vde, hsync, vsync, line_end, frame_end;
    vga_timing #(.W(W)) dut (.clk(clk), .rst_n(rst_n), .pix_ce(pix_ce),
        .hact(hact), .hss(hss), .hse(hse), .htot(htot), .vact(vact), .vss(vss), .vse(vse), .vtot(vtot),
        .h(h), .v(v), .x(x), .y(y), .hde(hde), .vde(vde), .hsync(hsync), .vsync(vsync),
        .line_end(line_end), .frame_end(frame_end));

    function legal(input [8*W-1:0] c);
        legal = c[7*W +: W] != 0 && c[7*W +: W] < c[6*W +: W] && c[6*W +: W] < c[5*W +: W] && c[5*W +: W] < c[4*W +: W] &&
                c[3*W +: W] != 0 && c[3*W +: W] < c[2*W +: W] && c[2*W +: W] < c[1*W +: W] && c[1*W +: W] < c[0 +: W];
    endfunction

    wire in_range = legal(cfg) && h != 0 && h <= htot && v != 0 && v <= vtot;
    wire pos_ok   = x == h - 1'b1 && y == v - 1'b1;
    wire hde_ok   = hde == (x < hact);
    wire vde_ok   = vde == (y < vact);
    wire hs_ok    = hsync == (x >= hss && x < hse);
    // vsync runs from (line vss-1, column hss) to (line vse-1, column hss)
    wire vs_ok    = vsync == ((v > vss || (v == vss && x >= hss)) && (v < vse || (v == vse && x < hss)));
    wire good     = in_range && pos_ok && hde_ok && vde_ok && hs_ok && vs_ok;
    // what a monitor needs, follows from the formulas
    wire quiet    = !(hde && hsync) && !(vde && vsync);

`ifdef BASE
    // the state in reset, with the reset settings, is a good state
    always @* assert (good);
`else
    // step: from ANY good state, reachable or not, the next state is good again
    reg was_good;
    always @(posedge clk) was_good <= good && legal(next);
    always @* assert (!was_good || (good && quiet));
`endif
endmodule
