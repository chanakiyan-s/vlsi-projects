`timescale 1ns/1ps
// Table of 2-bit saturating counters. 0,1 = "no", 2,3 = "yes".
// The update reads the counter as it is NOW, not as it was at prediction time,
// so two updates of one counter in neighbouring clocks both count.
module bp_counter_table #(
    parameter AW = 8                    // 2**AW counters
) (
    input  wire          clk,
    input  wire          rst_n,
    input  wire [AW-1:0] raddr,
    output wire          yes,           // top bit of the counter
    input  wire          we,
    input  wire [AW-1:0] waddr,
    input  wire          up             // 1: count up, 0: count down
);
    localparam N = 1 << AW;
    reg  [1:0] mem [0:N-1];
    wire [1:0] old = mem[waddr];
    integer k;

    assign yes = mem[raddr][1];

    wire [1:0] nxt = up ? (old == 2'd3 ? 2'd3 : old + 2'd1)
                        : (old == 2'd0 ? 2'd0 : old - 2'd1);

    always @(posedge clk or negedge rst_n)
        if (!rst_n)  for (k = 0; k < N; k = k + 1) mem[k] <= 2'd1;      // weakly "no"
        else if (we) mem[waddr] <= nxt;
endmodule
