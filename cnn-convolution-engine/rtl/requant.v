// Turns a wide accumulator into an 8-bit output, one per clock, 7 clocks delay:
//   out = clamp( round((acc + bias) * mult / 2^shift) + zp_out, act_min, act_max )
// round() is "half up". With act_min = zp_out the clamp is a ReLU.
module requant #(
    parameter AW      = 26,
    parameter MAXCOUT = 32,
    parameter OA      = (MAXCOUT > 1) ? $clog2(MAXCOUT) : 1
) (
    input  wire                 clk,
    input  wire                 rst_n,
    input  wire                 q_we,
    input  wire [OA-1:0]        q_addr,
    input  wire [53:0]          q_data,     // {shift[5:0], mult[15:0], bias[31:0]}
    input  wire signed [7:0]    zp_out,
    input  wire signed [7:0]    act_min,
    input  wire signed [7:0]    act_max,
    input  wire                 in_valid,
    input  wire signed [AW-1:0] in_acc,
    input  wire [OA-1:0]        in_ch,
    output wire                 out_valid,
    output reg  signed [7:0]    out_data
);
    reg [6:0] v;
    always @(posedge clk or negedge rst_n)
        if (!rst_n) v <= 7'd0;
        else        v <= {v[5:0], in_valid};
    assign out_valid = v[6];

    wire [53:0] q;
    ram_1r1w #(.W(54), .D(MAXCOUT)) u_q (
        .clk(clk), .we(q_we), .waddr(q_addr), .wdata(q_data),
        .re(1'b1), .raddr(in_ch), .rdata(q));

    reg signed [AW-1:0] acc1;
    reg signed [31:0]   sum2;
    reg        [15:0]   mult2;
    reg        [5:0]    sh2, sh3, sh4;
    reg signed [47:0]   prod3, prod4;
    reg signed [48:0]   t5;
    reg signed [9:0]    r6;

    // Keep one extra bit below the point and add it back in: this rounds half up.
    // This needs no variable rounding constant, and shift = 0 works too.
    wire signed [48:0] half = {prod4, 1'b0};
    wire signed [48:0] rnd  = (t5 >>> 1) + $signed({48'd0, t5[0]});
    wire signed [10:0] z    = 11'(r6) + 11'(zp_out);

    always @(posedge clk) begin
        acc1  <= in_acc;
        sum2  <= 32'(acc1) + $signed(q[31:0]);
        mult2 <= q[47:32];
        sh2   <= q[53:48];
        prod3 <= sum2 * $signed({1'b0, mult2});
        sh3   <= sh2;
        prod4 <= prod3;                         // room for multiplier retiming
        sh4   <= sh3;
        t5    <= half >>> sh4;
        r6    <= (rnd >  49'sd511) ?  10'sd511 :
                 (rnd < -49'sd512) ? -10'sd512 : rnd[9:0];
        out_data <= (z < 11'(act_min)) ? act_min :
                    (z > 11'(act_max)) ? act_max : z[7:0];
    end
endmodule
