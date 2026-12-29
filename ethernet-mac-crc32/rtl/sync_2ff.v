`timescale 1ns/1ps
// Two-flop synchroniser. A multi-bit bus may use it only if at most one bit
// changes at a time (Gray code).
// With SIM_CDC_STRESS defined (simulation only), every bit randomly arrives one
// cycle late, which is what metastability does on real silicon.
module sync_2ff #(parameter W = 1) (
    input  wire         clk,
    input  wire         rst_n,
    input  wire [W-1:0] d,
    output reg  [W-1:0] q
);
    (* ASYNC_REG = "TRUE" *) reg [W-1:0] meta;
`ifdef SIM_CDC_STRESS
    reg [W-1:0] prev, late;
    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin meta <= 0; q <= 0; prev <= 0; late = 0; end
        else begin
            late = $random;
            prev <= d;
            meta <= (d & ~late) | (prev & late);
            q    <= meta;
        end
`else
    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin meta <= 0; q <= 0; end
        else        begin meta <= d; q <= meta; end
`endif
endmodule
