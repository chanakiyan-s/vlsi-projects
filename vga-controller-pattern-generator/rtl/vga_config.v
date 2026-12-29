`timescale 1ns/1ps
// =============================================================================
// Settings with shadow registers
//   cfg_load copies the inputs into the shadow set at any time. The active set
//   changes only at the end of a frame, so no frame is ever drawn with a mix of
//   old and new settings. A custom timing that cannot work is refused.
// =============================================================================
module vga_config (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        pix_ce,
    input  wire        frame_end,
    input  wire        cfg_load,
    input  wire [2:0]  cfg_mode,       // 0-6 built in, 7 = cfg_custom
    input  wire [97:0] cfg_custom,     // same layout as vga_mode_rom
    input  wire [3:0]  cfg_pattern,
    input  wire [23:0] cfg_color,
    input  wire        cfg_osd,
    output reg         cfg_busy,       // loaded but not active yet
    output reg         cfg_err,        // one clock: settings refused
    output reg  [97:0] timing,
    output reg  [2:0]  mode,
    output reg  [3:0]  pattern,
    output reg  [23:0] color,
    output reg         osd,
    output reg  [15:0] frame_bcd,      // frames since the last change, for the text line
    output reg  [6:0]  frame_bin
);
    wire [97:0] rom;
    vga_mode_rom u_rom (.mode(cfg_mode), .timing(rom));

    wire [11:0] ha = cfg_custom[97:86], hs = cfg_custom[85:74], he = cfg_custom[73:62], ht = cfg_custom[61:50];
    wire [11:0] va = cfg_custom[49:38], vs = cfg_custom[37:26], ve = cfg_custom[25:14], vt = cfg_custom[13:2];
    // 256 pixels and 4 lines are the smallest picture the patterns can divide
    wire custom_ok = (ha[11:8] != 0) && (hs > ha) && (he > hs) && (ht > he) &&
                     (va[11:2] != 0) && (vs > va) && (ve > vs) && (vt > ve);
    wire accept = cfg_load && (cfg_mode != 3'd7 || custom_ok);
    wire apply  = pix_ce && frame_end && cfg_busy;

    reg [97:0] sh_timing;
    reg [2:0]  sh_mode;
    reg [3:0]  sh_pattern;
    reg [23:0] sh_color;
    reg        sh_osd;

    localparam [97:0] MODE0 = {12'd640, 12'd656, 12'd752, 12'd800, 12'd480, 12'd490, 12'd492, 12'd525, 2'b00};

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            cfg_busy <= 1'b1; cfg_err <= 1'b0;          // the reset settings become active like any others
            sh_timing <= MODE0; sh_mode <= 3'd0; sh_pattern <= 4'd1; sh_color <= 24'h2060C0; sh_osd <= 1'b0;
        end else begin
            cfg_err <= cfg_load && !accept;
            if (accept) begin
                sh_timing  <= (cfg_mode == 3'd7) ? cfg_custom : rom;
                sh_mode    <= cfg_mode;
                sh_pattern <= cfg_pattern;
                sh_color   <= cfg_color;
                sh_osd     <= cfg_osd;
                cfg_busy   <= 1'b1;                     // a load in the apply clock waits for the next frame
            end else if (apply)
                cfg_busy   <= 1'b0;
        end
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            timing <= MODE0; mode <= 3'd0; pattern <= 4'd1; color <= 24'h2060C0; osd <= 1'b0;
            frame_bcd <= 16'd0; frame_bin <= 7'd0;
        end else if (apply) begin
            timing <= sh_timing; mode <= sh_mode; pattern <= sh_pattern; color <= sh_color; osd <= sh_osd;
            frame_bcd <= 16'd0; frame_bin <= 7'd0;
        end else if (pix_ce && frame_end) begin
            frame_bin <= frame_bin + 7'd1;
            if (frame_bcd[3:0] != 4'd9)        frame_bcd[3:0] <= frame_bcd[3:0] + 4'd1;
            else begin
                frame_bcd[3:0] <= 4'd0;
                if (frame_bcd[7:4] != 4'd9)    frame_bcd[7:4] <= frame_bcd[7:4] + 4'd1;
                else begin
                    frame_bcd[7:4] <= 4'd0;
                    if (frame_bcd[11:8] != 4'd9) frame_bcd[11:8] <= frame_bcd[11:8] + 4'd1;
                    else begin
                        frame_bcd[11:8]  <= 4'd0;
                        frame_bcd[15:12] <= (frame_bcd[15:12] == 4'd9) ? 4'd0 : frame_bcd[15:12] + 4'd1;
                    end
                end
            end
        end
    end
endmodule
