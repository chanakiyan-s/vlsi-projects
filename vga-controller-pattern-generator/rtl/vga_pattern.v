`timescale 1ns/1ps
// =============================================================================
// Pattern generator, one pixel per clock, no multiplier and no divider
//   0 solid colour      1 eight colour bars   2 grey, red, green, blue ramps
//   3 32-pixel checker  4 one-pixel checker   5 border, grid and centre cross
//   6 moving box        7 rings (zone plate)  8 PRBS-23 noise
//   9 external stream   10-15 black
// Inputs describe the pixel in stage 0. rgb is valid three clocks later.
// frame_end and the settings belong to stage 0 and change only in blanking.
// =============================================================================
module vga_pattern #(
    parameter BOX  = 64,               // side of the moving box
    parameter STEP = 4                 // pixels per frame
)(
    input  wire        clk,
    input  wire        rst_n,
    input  wire        pix_ce,
    input  wire        frame_end,
    input  wire        restart,        // with frame_end: new settings start now
    input  wire [11:0] hact, vact,
    input  wire [3:0]  pattern,
    input  wire [23:0] color,
    input  wire [6:0]  frame_bin,
    input  wire        hde0, vde0,
    input  wire [11:0] x0, y0,
    // stage 2 position flags, also used by the stream input
    output reg         de2, sof2, eol2, eof2,
    input  wire [23:0] stream_rgb,     // stage 2
    output reg  [23:0] rgb             // stage 3
);
    // ------------------------------------------------- constants of one frame
    // Sums that change only between frames sit in registers, so that no path in
    // the pixel pipeline has to add first and compare afterwards. They are ready
    // two clocks after frame_end, in the clock that needs them first.
    reg  [11:0] rx, ry;                // room for the box to move
    reg  [12:0] bx_end, by_end;
    reg  [11:0] hact_m1, vact_m1;
    reg  [12:0] lstep, sstep;          // 256 - hact and 4 - vact, two's complement
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            rx <= 12'd0; ry <= 12'd0; bx_end <= 13'd0; by_end <= 13'd0;
            hact_m1 <= 12'd0; vact_m1 <= 12'd0; lstep <= 13'd0; sstep <= 13'd0;
        end else if (pix_ce) begin
            rx      <= (hact > BOX[11:0]) ? hact - BOX[11:0] : 12'd0;
            ry      <= (vact > BOX[11:0]) ? vact - BOX[11:0] : 12'd0;
            bx_end  <= {1'b0, bx} + BOX[12:0];
            by_end  <= {1'b0, by} + BOX[12:0];
            hact_m1 <= hact - 12'd1;
            vact_m1 <= vact - 12'd1;
            lstep   <= 13'd256 - {1'b0, hact};
            sstep   <= 13'd4 - {1'b0, vact};
        end
    end

    // ------------------------------------------------------------ moving box
    reg  [11:0] bx, by;
    reg         bx_dir, by_dir;        // 1 = towards the top left
    // one step along one axis; returns {direction, position}
    function [12:0] move(input dir, input [11:0] p, input [11:0] room);
        if (!dir) move = ({1'b0, p} + STEP[12:0] >= {1'b0, room}) ? {1'b1, room} : {1'b0, p + STEP[11:0]};
        else      move = (p <= STEP[11:0])                        ? {1'b0, 12'd0} : {1'b1, p - STEP[11:0]};
    endfunction
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            bx <= 12'd0; by <= 12'd0; bx_dir <= 1'b0; by_dir <= 1'b0;
        end else if (pix_ce && frame_end) begin
            if (restart) begin
                bx <= 12'd0; by <= 12'd0; bx_dir <= 1'b0; by_dir <= 1'b0;
            end else begin
                {bx_dir, bx} <= move(bx_dir, bx, rx);
                {by_dir, by} <= move(by_dir, by, ry);
            end
        end
    end

    // ------------------------------------------- stage 1: position registered
    reg        hde1, vde1;
    reg [11:0] x1, y1;
    // ------------------------------------------- stage 2: flags of this pixel
    reg        checker2, fine2, edge2, grid2, cross2, box2;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            hde1 <= 1'b0; vde1 <= 1'b0; x1 <= 12'd0; y1 <= 12'd0;
            de2 <= 1'b0; sof2 <= 1'b0; eol2 <= 1'b0; eof2 <= 1'b0;
            checker2 <= 1'b0; fine2 <= 1'b0; edge2 <= 1'b0; grid2 <= 1'b0; cross2 <= 1'b0; box2 <= 1'b0;
        end else if (pix_ce) begin
            hde1 <= hde0; vde1 <= vde0; x1 <= x0; y1 <= y0;
            de2  <= hde1 && vde1;
            sof2 <= hde1 && vde1 && x1 == 12'd0 && y1 == 12'd0;
            eol2 <= hde1 && vde1 && last_x;
            eof2 <= hde1 && vde1 && last_x && last_y;
            checker2 <= x1[5] ^ y1[5];
            fine2    <= x1[0] ^ y1[0];
            edge2    <= x1 == 12'd0 || y1 == 12'd0 || last_x || last_y;
            grid2    <= x1[4:0] == 5'd0 || y1[4:0] == 5'd0;
            cross2   <= x1 == {1'b0, hact[11:1]} || y1 == {1'b0, vact[11:1]};
            box2     <= x1 >= bx && {1'b0, x1} < bx_end &&
                        y1 >= by && {1'b0, y1} < by_end;
        end
    end
    wire last_x = (x1 == hact_m1);
    wire last_y = (y1 == vact_m1);

    // ------------------------------------ running values, valid with stage 2
    // They restart while the stage before them is blank. New settings arrive
    // with stage 0 of pixel 0, two clocks before that pixel reaches stage 2.

    // level = floor(256 x / hact), strip = floor(4 y / vact), like Bresenham's line
    reg  [7:0]  level;
    reg  [11:0] lacc;
    reg  [1:0]  strip;
    reg  [11:0] sacc;
    wire [12:0] ldif = {1'b0, lacc} + lstep;               // remainder + 256 - hact
    wire [12:0] sdif = {1'b0, sacc} + sstep;
    wire        lcar = !ldif[12];                          // not negative: next level
    wire        scar = !sdif[12];

    // phase = x^2 - hc x + y^2 - vc y, from differences only: (x+1)^2 - x^2 = 2x + 1
    // This is the squared distance to the centre, minus a constant.
    reg  [11:0] ph, ph_line, hinc, vinc;

    // PRBS-23 (ITU-T O.150: x^23 + x^18 + 1), 24 new bits per pixel, first bit = red MSB
    reg  [22:0] prbs;
    reg  [23:0] noise;
    reg  [22:0] pn;
    integer k;
    always @* begin
        pn = prbs;
        for (k = 23; k >= 0; k = k - 1) begin
            noise[k] = pn[22] ^ pn[17];
            pn = {pn[21:0], noise[k]};
        end
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            level <= 8'd0; lacc <= 12'd0; strip <= 2'd0; sacc <= 12'd0;
            ph <= 12'd0; ph_line <= 12'd0; hinc <= 12'd0; vinc <= 12'd0; prbs <= {23{1'b1}};
        end else if (pix_ce) begin
            if (de2) begin
                level <= level + {7'd0, lcar};
                lacc  <= lcar ? ldif[11:0] : lacc + 12'd256;
                ph    <= ph + hinc;
                hinc  <= hinc + 12'd2;
                if (pattern == 4'd8) prbs <= pn;           // stands still when not shown
            end else begin
                level <= 8'd0; lacc <= 12'd0;
                ph    <= ph_line;
                hinc  <= 12'd1 - {hact[11:1], 1'b0};
            end
            if (!vde1) begin
                strip   <= 2'd0; sacc <= 12'd0;
                ph_line <= {frame_bin, 5'd0};              // makes the rings move
                vinc    <= 12'd1 - {vact[11:1], 1'b0};
                prbs    <= {23{1'b1}};                     // every frame is the same
            end else if (eol2) begin
                strip   <= strip + {1'b0, scar};
                sacc    <= scar ? sdif[11:0] : sacc + 12'd4;
                ph_line <= ph_line + vinc;
                vinc    <= vinc + 12'd2;
            end
        end
    end

    // ------------------------------------------------------ stage 3: the pixel
    wire [7:0] ring = ph[11] ? ~ph[10:3] : ph[10:3];       // triangle wave
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) rgb <= 24'd0;
        else if (pix_ce) case (pattern)
            4'd0: rgb <= color;
            // white, yellow, cyan, green, magenta, red, blue, black
            4'd1: rgb <= {{8{~level[6]}}, {8{~level[7]}}, {8{~level[5]}}};
            4'd2: rgb <= {level & {8{strip == 2'd0 || strip == 2'd1}},
                          level & {8{strip == 2'd0 || strip == 2'd2}},
                          level & {8{strip == 2'd0 || strip == 2'd3}}};
            4'd3: rgb <= checker2 ? color : 24'hFFFFFF;
            4'd4: rgb <= {24{fine2}};
            4'd5: rgb <= edge2 ? 24'hFFFFFF : cross2 ? 24'hFF0000 : grid2 ? 24'h606060 : 24'h000000;
            4'd6: rgb <= box2 ? 24'hFFFFFF : color;
            4'd7: rgb <= {3{ring}};
            4'd8: rgb <= noise;
            4'd9: rgb <= stream_rgb;
            default: rgb <= 24'd0;
        endcase
    end
endmodule
