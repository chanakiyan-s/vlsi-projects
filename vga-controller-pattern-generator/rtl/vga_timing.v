`timescale 1ns/1ps
// =============================================================================
// Timing generator
//   The counters start at 1. "h == hact" then means "this is the last active
//   pixel", so every event needs one equality compare and no "minus 1".
//   Everything here is a register and describes the pixel of the current clock.
//
//   VSYNC changes together with the leading edge of HSYNC, as VESA and CTA-861
//   draw it, not at the start of the active line.
// =============================================================================
module vga_timing #(parameter W = 12) (
    input  wire         clk,
    input  wire         rst_n,
    input  wire         pix_ce,
    input  wire [W-1:0] hact, hss, hse, htot,
    input  wire [W-1:0] vact, vss, vse, vtot,
    output reg  [W-1:0] h,             // 1 to htot
    output reg  [W-1:0] v,             // 1 to vtot
    output reg  [W-1:0] x,             // h - 1
    output reg  [W-1:0] y,             // v - 1
    output reg          hde,
    output reg          vde,
    output reg          hsync,         // 1 = active, polarity is added outside
    output reg          vsync,
    output wire         line_end,
    output wire         frame_end      // last clock of the frame
);
    assign line_end  = (h == htot);
    assign frame_end = line_end && (v == vtot);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            // last clock of a 640x480 frame, so the first clock starts a frame
            h <= RST_H; v <= RST_V; x <= RST_H - 1'b1; y <= RST_V - 1'b1;
            hde <= 1'b0; vde <= 1'b0; hsync <= 1'b0; vsync <= 1'b0;
        end else if (pix_ce) begin
            h <= h + 1'b1;
            x <= x + 1'b1;
            if (h == hact) hde   <= 1'b0;
            if (h == hss)  hsync <= 1'b1;
            if (h == hse)  hsync <= 1'b0;
            if (h == hss) begin
                if (v == vss) vsync <= 1'b1;
                if (v == vse) vsync <= 1'b0;
            end
            if (line_end) begin
                h <= {{W-1{1'b0}}, 1'b1}; x <= {W{1'b0}}; hde <= 1'b1;
                v <= v + 1'b1; y <= y + 1'b1;
                if (v == vact) vde <= 1'b0;
                if (v == vtot) begin
                    v <= {{W-1{1'b0}}, 1'b1}; y <= {W{1'b0}}; vde <= 1'b1;
                end
            end
        end
    end
    localparam [W-1:0] RST_H = 800, RST_V = 525;
endmodule
