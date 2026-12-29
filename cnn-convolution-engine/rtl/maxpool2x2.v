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

    assign drained = all_in && !bv && !cv && !m_valid;

    // Constants of this image, ready long before go
    reg [DIMW-1:0] w_m1, h_m1, x_end, y_end;
    reg [OW-1:0]   cout_m1;
    always @(posedge clk) begin
        w_m1    <= w - 1'b1;
        h_m1    <= h - 1'b1;
        cout_m1 <= cout - 1'b1;
        x_end   <= (pool ? {w[DIMW-1:1], 1'b0} : w) - 1'b1;     // pixel that gives the last output
        y_end   <= (pool ? {h[DIMW-1:1], 1'b0} : h) - 1'b1;
    end

    wire en = !m_valid || m_ready;
    assign in_ready = en;
    wire acc    = in_valid && en;
    wire last_c = (c == cout_m1);
    wire last_x = (x == w_m1);
    wire last_y = (y == h_m1);
    wire last_v = last_c && x == x_end && y == y_end;

    // Three stages: A reads the running maximum, B picks the newest copy of it,
    // C compares and writes back. With one or two channels the same word returns
    // before it is written, so B and C hand it over directly (forwarding).
    reg                bv, b_first, b_out, b_last, b_keep, b_hit;
    reg signed [7:0]   b_val, b_new;
    reg [PA-1:0]       b_addr;
    reg                cv, c_first, c_out, c_last, c_keep;
    reg signed [7:0]   c_val, c_old;
    reg [PA-1:0]       c_addr;
    wire signed [7:0]  old;
    wire signed [7:0]  mx = (!c_first && c_old > c_val) ? c_old : c_val;

    ram_1r1w #(.W(8), .D(PLD)) u_max (
        .clk(clk), .we(cv && en && pool && c_keep), .waddr(c_addr), .wdata(mx),
        .re(acc), .raddr(addr), .rdata(old));

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            x <= 0; y <= 0; c <= 0; base <= 0; addr <= 0;
            all_in <= 1'b0; bv <= 1'b0; cv <= 1'b0; m_valid <= 1'b0;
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
                cv      <= bv;
                m_valid <= cv && c_out;
            end
        end
    end

    always @(posedge clk) begin
        if (acc) begin
            b_val   <= in_data;
            b_addr  <= addr;
            b_first <= !pool || (!x[0] && !y[0]);
            b_out   <= !pool || (x[0] && y[0]);
            b_last  <= last_v;
            // An odd last column is dropped. Its address can lie outside the memory
            // and wrap around, so it must not be written or forwarded.
            b_keep  <= x[0] || !last_x;
            b_hit   <= cv && c_keep && (c_addr == addr);      // C writes it in this very clock
            b_new   <= mx;
        end
        if (en) begin
            c_val   <= b_val;
            c_addr  <= b_addr;
            c_first <= b_first;
            c_out   <= b_out;
            c_last  <= b_last;
            c_keep  <= b_keep;
            c_old   <= (cv && c_keep && c_addr == b_addr) ? mx : b_hit ? b_new : old;
        end
        if (en && cv && c_out) begin
            m_data <= mx;
            m_last <= c_last;
        end
    end
endmodule
