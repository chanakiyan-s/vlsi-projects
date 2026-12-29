// Input side: takes the image (row by row, channels innermost), keeps the last
// two rows in a line memory and fills one 3-pixel column per channel into one
// of four column banks. After each column it offers a window token.
//
// Three banks hold the window that is being computed, the fourth is filled in
// the meantime. That is why loading costs no time when there is enough work.
module conv_loader #(
    parameter DIMW   = 12,
    parameter MAXCIN = 32,
    parameter LBD    = 1024,
    parameter CW     = $clog2(MAXCIN + 1),
    parameter BA     = (MAXCIN > 1) ? $clog2(MAXCIN) : 1
) (
    input  wire            clk,
    input  wire            rst_n,
    input  wire            go,          // pulse: begin a new image

    input  wire [DIMW-1:0] w,
    input  wire [DIMW-1:0] h,
    input  wire [CW-1:0]   cin,
    input  wire            pad,
    input  wire            stride2,

    input  wire            s_valid,
    output wire            s_ready,
    input  wire [7:0]      s_data,
    input  wire            s_last,
    output reg             last_err,    // s_last was not on the last value
    output wire            busy,

    output wire            col_we,      // column bank write: {row y-2, row y-1, row y}
    output wire [1:0]      col_bank,
    output wire [BA-1:0]   col_addr,
    output wire [23:0]     col_data,

    output reg             win_valid,
    input  wire            win_take,
    output reg             win_skip,    // no output belongs to this column
    output reg  [1:0]      win_bank,    // bank of the right-hand column
    output reg  [3:0]      win_mask     // {left, right, top, bottom} is padding
);
    localparam LA = $clog2(LBD);

    reg            run;
    reg [DIMW-1:0] x, y;
    reg [CW-1:0]   c;
    reg [1:0]      bank;
    reg [LA-1:0]   addr;

    reg [DIMW-1:0] w_m1, h_m1;          // ready long before go
    reg [CW-1:0]   cin_m1;
    always @(posedge clk) begin
        w_m1 <= w - 1'b1; h_m1 <= h - 1'b1; cin_m1 <= cin - 1'b1;
    end

    assign busy = run || win_valid;

    // One extra padding column (row) is visited only if a window needs it.
    wire vx     = pad && (!stride2 || w[0]);
    wire vy     = pad && (!stride2 || h[0]);
    wire vcol   = (x == w);
    wire vrow   = (y == h);
    wire last_x = vx ? vcol : (x == w_m1);
    wire last_y = vy ? vrow : (y == h_m1);
    wire last_c = (c == cin_m1);

    // A new column may overwrite the oldest bank only after the token before it
    // was taken: from then on no running window reads that bank.
    wire ld_ok   = !win_valid || win_take;
    wire need_in = !vrow && !vcol;
    assign s_ready = run && ld_ok && need_in;
    wire step    = run && ld_ok && (s_valid || !need_in);
    wire col_end = step && (vcol || last_c);

    // Is there a window whose right column is x and whose bottom row is y?
    wire hit_x = (pad ? (x != 0) : (x > 1)) && (!stride2 || x[0] == pad);
    wire hit_y = (pad ? (y != 0) : (y > 1)) && (!stride2 || y[0] == pad);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            run <= 1'b0; x <= 0; y <= 0; c <= 0; bank <= 0; addr <= 0;
            win_valid <= 1'b0; last_err <= 1'b0;
        end else begin
            if (go) begin
                run <= 1'b1; x <= 0; y <= 0; c <= 0; addr <= 0;
                last_err <= 1'b0;
            end else if (step) begin
                c <= (vcol || last_c) ? {CW{1'b0}} : c + 1'b1;
                if (!vcol) addr <= addr + 1'b1;
                if (col_end) begin
                    bank <= bank + 1'b1;
                    x    <= last_x ? {DIMW{1'b0}} : x + 1'b1;
                    if (last_x) begin
                        addr <= 0;
                        y    <= y + 1'b1;
                        if (last_y) run <= 1'b0;
                    end
                end
                if (need_in && s_last != (last_c && x == w_m1 && y == h_m1))
                    last_err <= 1'b1;
            end
            if (col_end)       win_valid <= 1'b1;
            else if (win_take) win_valid <= 1'b0;
        end
    end

    // Without padding, x = 1 and y = 1 never complete a window, so the mask is harmless.
    always @(posedge clk) if (col_end) begin
        win_skip <= !(hit_x && hit_y);
        win_bank <= bank;
        win_mask <= {x == 1, vcol, y == 1, vrow};
    end

    // Line memory: each word holds the pixels of the two rows above.
    reg            ld1_v;
    reg [LA-1:0]   ld1_addr;
    reg [BA-1:0]   ld1_c;
    reg [1:0]      ld1_bank;
    reg [7:0]      ld1_pix;
    wire [15:0]    above;               // {row y-2, row y-1}

    always @(posedge clk or negedge rst_n)
        if (!rst_n) ld1_v <= 1'b0;
        else        ld1_v <= step && !vcol;

    always @(posedge clk) if (step) begin
        ld1_addr <= addr;
        ld1_c    <= c[BA-1:0];
        ld1_bank <= bank;
        ld1_pix  <= s_data;
    end

    ram_1r1w #(.W(16), .D(LBD)) u_lines (
        .clk(clk), .we(ld1_v), .waddr(ld1_addr), .wdata({above[7:0], ld1_pix}),
        .re(step), .raddr(addr), .rdata(above));

    assign col_we   = ld1_v;
    assign col_bank = ld1_bank;
    assign col_addr = ld1_c;
    assign col_data = {above, ld1_pix};
endmodule
