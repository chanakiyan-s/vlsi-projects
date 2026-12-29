// Output side: optional 2x2 maximum with stride 2, one value per clock.
// It also counts the outputs, so it knows the last value of the image.
// An odd last row or column is dropped, as in most frameworks.
module maxpool2x2 #(
    parameter DIMW    = 12,
    parameter MAXCOUT = 32,
    parameter PLD     = 512,
    parameter OW      = $clog2(MAXCOUT + 1)
) (
    input  wire              clk,
    input  wire              rst_n,
    input  wire              go,
    input  wire              pool,
    input  wire [DIMW-1:0]   w,         // size before pooling
    input  wire [DIMW-1:0]   h,
    input  wire [OW-1:0]     cout,

    input  wire              in_valid,
    output wire              in_ready,
    input  wire signed [7:0] in_data,

    output reg               m_valid,
    input  wire              m_ready,
    output reg  signed [7:0] m_data,
    output reg               m_last,
    output wire              drained    // the whole image has left; holds until go
);
    localparam PA = $clog2(PLD);

    reg [DIMW-1:0] x, y;
    reg [OW-1:0]   c;
    reg [PA-1:0]   base, addr;          // base: first channel of this 2x2 column
    reg            all_in;

    assign drained = all_in && !bv && !m_valid;

    wire en = !m_valid || m_ready;
    assign in_ready = en;
    wire acc    = in_valid && en;
    wire last_c = (c == cout - 1'b1);
    wire last_x = (x == w - 1'b1);
    wire last_y = (y == h - 1'b1);
    wire end_x  = pool ? (x[0] && x[DIMW-1:1] == w[DIMW-1:1] - 1'b1) : last_x;
    wire end_y  = pool ? (y[0] && y[DIMW-1:1] == h[DIMW-1:1] - 1'b1) : last_y;

    // Stage B: compare with the running maximum and write it back
    reg                bv, b_first, b_out, b_last, b_fwd;
    reg signed [7:0]   b_val, b_fwd_d;
    reg [PA-1:0]       b_addr;
    wire signed [7:0]  old;
    wire signed [7:0]  cur = b_fwd ? b_fwd_d : old;
    wire signed [7:0]  mx  = (!b_first && cur > b_val) ? cur : b_val;

    ram_1r1w #(.W(8), .D(PLD)) u_max (
        .clk(clk), .we(bv && en && pool), .waddr(b_addr), .wdata(mx),
        .re(acc), .raddr(addr), .rdata(old));

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            x <= 0; y <= 0; c <= 0; base <= 0; addr <= 0;
            all_in <= 1'b0; bv <= 1'b0; m_valid <= 1'b0;
        end else begin
            if (go) begin
                x <= 0; y <= 0; c <= 0; base <= 0; addr <= 0; all_in <= 1'b0;
            end else if (acc) begin
                c    <= last_c ? {OW{1'b0}} : c + 1'b1;
                addr <= addr + 1'b1;
                if (last_c) begin
                    x <= last_x ? {DIMW{1'b0}} : x + 1'b1;
                    if (last_x) begin
                        base <= 0; addr <= 0;
                        y    <= y + 1'b1;
                        if (last_y) all_in <= 1'b1;
                    end else if (x[0]) base <= addr + 1'b1;
                    else               addr <= base;    // second column: same words again
                end
            end
            if (en) begin
                bv      <= acc;
                m_valid <= bv && b_out;
            end
        end
    end

    always @(posedge clk) begin
        if (acc) begin
            b_val   <= in_data;
            b_addr  <= addr;
            b_first <= !pool || (!x[0] && !y[0]);
            b_out   <= !pool || (x[0] && y[0]);
            b_last  <= last_c && end_x && end_y;
            // With one channel the same word is needed in the very next clock.
            b_fwd   <= bv && (b_addr == addr);
            b_fwd_d <= mx;
        end
        if (en && bv && b_out) begin
            m_data <= mx;
            m_last <= b_last;
        end
    end
endmodule
