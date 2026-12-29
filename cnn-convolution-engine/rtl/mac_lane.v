// One lane: nine multipliers, a pipelined adder tree and an accumulator.
module mac_lane #(
    parameter AW = 25
) (
    input  wire                 clk,
    input  wire [80:0]          px,     // nine signed 9-bit pixels (zero point removed)
    input  wire [71:0]          wt,     // nine signed 8-bit weights
    input  wire                 acc_en,    // three clocks after px and wt
    input  wire                 acc_first,
    output reg  signed [AW-1:0] acc
);
    // Largest product: 255 * -128 = -32,640, so 16 bits hold it. Nine of them: 293,760, 20 bits.
    reg signed [15:0] p [0:8];
    reg signed [17:0] s [0:2];
    reg signed [19:0] t;
    integer i;

    always @(posedge clk) begin
        for (i = 0; i < 9; i = i + 1)
            p[i] <= 16'($signed(px[9*i +: 9]) * $signed(wt[8*i +: 8]));
        for (i = 0; i < 3; i = i + 1)
            s[i] <= 18'(p[3*i]) + 18'(p[3*i+1]) + 18'(p[3*i+2]);
        t <= 20'(s[0]) + 20'(s[1]) + 20'(s[2]);
        if (acc_en) acc <= (acc_first ? {AW{1'b0}} : acc) + AW'(t);
    end
endmodule
