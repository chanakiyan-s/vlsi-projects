// Everything below one column of the array: accumulator memory, bias, scaling to int8.
// The control word arrives one clock before the partial sum and is passed on to the next lane,
// so all lanes run the same program, each one clock later than its left neighbour.
//   first tile of a row:   sum = bias   + partial sum
//   later tiles:           sum = stored + partial sum
//   last tile:             the sum goes to the scaling unit instead of the memory
module lane #(
    parameter SW = 19, parameter MAW = 6, parameter QAW = 5
) (
    input  wire                 clk, rst_n,
    // control, one clock ahead of psum
    input  wire                 c_v, c_first, c_last,
    input  wire [MAW-1:0]       c_m,
    input  wire [QAW-1:0]       c_q,
    output reg                  n_v, n_first, n_last,
    output reg  [MAW-1:0]       n_m,
    output reg  [QAW-1:0]       n_q,
    input  wire signed [SW-1:0] psum,
    // scaling settings of this column: {shift[5:0], mult[15:0], bias[31:0]}
    input  wire                 q_we,
    input  wire [QAW-1:0]       q_waddr,
    input  wire [53:0]          q_wdata,
    input  wire signed [7:0]    zp, lo, hi,
    output wire                 o_v,
    output wire [7:0]           o_d
);
    wire [31:0] stored;
    wire [53:0] q;

    always @(posedge clk or negedge rst_n)
        if (!rst_n) n_v <= 1'b0;
        else        n_v <= c_v;
    always @(posedge clk) begin
        n_first <= c_first;
        n_last  <= c_last;
        n_m     <= c_m;
        n_q     <= c_q;
    end

    // n_* now belong to psum, stored and q
    reg  signed [31:0] sum;
    reg  [15:0]        mult;
    reg  [5:0]         sh1, sh2;
    reg                v1, last1;
    reg  [MAW-1:0]     m1;
    always @(posedge clk or negedge rst_n)
        if (!rst_n) v1 <= 1'b0;
        else        v1 <= n_v;
    always @(posedge clk) begin
        sum   <= (n_first ? q[31:0] : stored) + {{(32-SW){psum[SW-1]}}, psum};
        mult  <= q[47:32];
        sh1   <= q[53:48];
        last1 <= n_last;
        m1    <= n_m;
    end

    // The same word is read again at least N clocks later (a tile takes N clocks or more),
    // so the two clocks between read and write need no forwarding.
    ram_1r1w #(.W(32), .AW(MAW)) u_acc (.clk(clk), .we(v1 && !last1), .waddr(m1), .wdata(sum),
                                        .re(c_v), .raddr(c_m), .rdata(stored));
    ram_1r1w #(.W(54), .AW(QAW)) u_q   (.clk(clk), .we(q_we), .waddr(q_waddr), .wdata(q_wdata),
                                        .re(c_v), .raddr(c_q), .rdata(q));

    // Extend first, then multiply: 48'(sum * mult) would compute the product in 32 bits.
    wire signed [47:0] sum_x  = {{16{sum[31]}}, sum};
    wire signed [47:0] mult_x = {32'd0, mult};
    reg  signed [47:0] prod;
    always @(posedge clk) begin
        prod <= sum_x * mult_x;
        sh2  <= sh1;
    end
    round_clamp u_rc (.clk(clk), .prod(prod), .shift(sh2), .zp(zp), .lo(lo), .hi(hi), .out(o_d));
    delay #(.W(1), .D(3), .RST(1)) u_v (.clk(clk), .rst_n(rst_n), .d(v1 && last1), .q(o_v));
endmodule
