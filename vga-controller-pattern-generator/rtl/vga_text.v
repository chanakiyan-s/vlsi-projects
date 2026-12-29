`timescale 1ns/1ps
// =============================================================================
// Text line "640X480@60    P01 F0000": mode, pattern and frame number
//   24 characters of 8x8 dots, each dot 2x2 pixels, at x = 16 to 399, y = 16 to 31.
//   Inputs are stage 0, outputs are valid three clocks later, like the pattern.
// =============================================================================
module vga_text (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        pix_ce,
    input  wire        en,
    input  wire [2:0]  mode,
    input  wire [3:0]  pattern,
    input  wire [15:0] frame_bcd,
    input  wire [11:0] x0, y0,
    output reg         on3,            // inside the text line
    output wire        ink3            // this dot belongs to a letter
);
    // glyph codes: 0-9 digits, then the few letters that are needed
    localparam [4:0] SP = 5'd10, AT = 5'd11, LX = 5'd12, LP = 5'd13, LF = 5'd14,
                     LC = 5'd15, LU = 5'd16, LS = 5'd17, LT = 5'd18, LO = 5'd19, LM = 5'd20;
    reg [59:0] name;                   // 12 characters
    always @* case (mode)
        3'd0: name = {5'd6, 5'd4, 5'd0, LX, 5'd4, 5'd8, 5'd0, AT, 5'd6, 5'd0, SP, SP};
        3'd1: name = {5'd8, 5'd0, 5'd0, LX, 5'd6, 5'd0, 5'd0, AT, 5'd6, 5'd0, SP, SP};
        3'd2: name = {5'd1, 5'd0, 5'd2, 5'd4, LX, 5'd7, 5'd6, 5'd8, AT, 5'd6, 5'd0, SP};
        3'd3: name = {5'd1, 5'd2, 5'd8, 5'd0, LX, 5'd7, 5'd2, 5'd0, AT, 5'd6, 5'd0, SP};
        3'd4: name = {5'd1, 5'd2, 5'd8, 5'd0, LX, 5'd1, 5'd0, 5'd2, 5'd4, AT, 5'd6, 5'd0};
        3'd5: name = {5'd1, 5'd4, 5'd4, 5'd0, LX, 5'd9, 5'd0, 5'd0, AT, 5'd6, 5'd0, SP};
        3'd6: name = {5'd1, 5'd9, 5'd2, 5'd0, LX, 5'd1, 5'd0, 5'd8, 5'd0, AT, 5'd6, 5'd0};
        default: name = {LC, LU, LS, LT, LO, LM, SP, SP, SP, SP, SP, SP};
    endcase
    wire       tens = pattern >= 4'd10;
    wire [3:0] ones = tens ? pattern - 4'd10 : pattern;

    // stage 1
    reg        on1;
    reg  [4:0] cell1;                  // 1 to 24
    reg  [2:0] row1, col1;
    // stage 2
    reg        on2;
    reg  [4:0] glyph2;
    reg  [2:0] row2, col2;
    // stage 3
    wire [4:0] dots;
    reg  [4:0] dots3;
    reg  [2:0] col3;

    reg  [4:0] glyph;
    always @* case (cell1)
        5'd2:  glyph = name[59:55];
        5'd3:  glyph = name[54:50];
        5'd4:  glyph = name[49:45];
        5'd5:  glyph = name[44:40];
        5'd6:  glyph = name[39:35];
        5'd7:  glyph = name[34:30];
        5'd8:  glyph = name[29:25];
        5'd9:  glyph = name[24:20];
        5'd10: glyph = name[19:15];
        5'd11: glyph = name[14:10];
        5'd12: glyph = name[9:5];
        5'd13: glyph = name[4:0];
        5'd15: glyph = LP;
        5'd16: glyph = {4'd0, tens};
        5'd17: glyph = {1'b0, ones};
        5'd19: glyph = LF;
        5'd20: glyph = {1'b0, frame_bcd[15:12]};
        5'd21: glyph = {1'b0, frame_bcd[11:8]};
        5'd22: glyph = {1'b0, frame_bcd[7:4]};
        5'd23: glyph = {1'b0, frame_bcd[3:0]};
        default: glyph = SP;
    endcase

    font_rom u_font (.glyph(glyph2), .row(row2), .dots(dots));

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            on1 <= 1'b0; cell1 <= 5'd0; row1 <= 3'd0; col1 <= 3'd0;
            on2 <= 1'b0; glyph2 <= SP;  row2 <= 3'd0; col2 <= 3'd0;
            on3 <= 1'b0; dots3 <= 5'd0; col3 <= 3'd0;
        end else if (pix_ce) begin
            on1   <= en && y0[11:4] == 8'd1 && x0[11:4] >= 8'd1 && x0[11:4] <= 8'd24;
            cell1 <= x0[8:4]; row1 <= y0[3:1]; col1 <= x0[3:1];
            on2   <= on1; glyph2 <= glyph; row2 <= row1; col2 <= col1;
            on3   <= on2; dots3 <= dots; col3 <= col2;
        end
    end
    // the letter uses dot columns 1 to 5 of 8
    assign ink3 = (col3 >= 3'd1) && (col3 <= 3'd5) && dots3[3'd5 - col3];
endmodule
