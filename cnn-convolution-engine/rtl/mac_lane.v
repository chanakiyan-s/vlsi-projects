// One lane: nine multipliers, a pipelined adder tree and an accumulator.
module mac_lane #(
    parameter AW = 26
) (
    input  wire                 clk,
    input  wire [80:0]          px,     // nine signed 9-bit pixels (zero point removed)
    input  wire [71:0]          wt,     // nine signed 8-bit weights
    input  wire                 acc_en,    // three clocks after px and wt
    input  wire                 acc_first,
    output reg  signed [AW-1:0] acc
);
    reg signed [16:0] p [0:8];
    reg signed [18:0] s [0:2];
    reg signed [20:0] t;
    integer i;

    always @(posedge clk) begin
        for (i = 0; i < 9; i = i + 1)
            p[i] <= $signed(px[9*i +: 9]) * $signed(wt[8*i +: 8]);
        for (i = 0; i < 3; i = i + 1)
            s[i] <= 19'(p[3*i]) + 19'(p[3*i+1]) + 19'(p[3*i+2]);
        t <= 21'(s[0]) + 21'(s[1]) + 21'(s[2]);
        if (acc_en) acc <= (acc_first ? {AW{1'b0}} : acc) + AW'(t);
    end
endmodule
