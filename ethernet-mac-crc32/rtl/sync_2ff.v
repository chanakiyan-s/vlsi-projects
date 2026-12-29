`timescale 1ns/1ps
// Two-flop synchroniser. A multi-bit bus may use it only if at most one bit
// changes at a time (Gray code).
// With SIM_CDC_STRESS defined (simulation only), every bit that changed in the
// last 1.5 ns before the clock edge is randomly seen or missed on its own. That
// models metastability and unequal wire delays. The 1.5 ns must stay below one
// source clock period, exactly like the max-delay constraint on real hardware.
module sync_2ff #(parameter W = 1) (
    input  wire         clk,
    input  wire         rst_n,
    input  wire [W-1:0] d,
    output reg  [W-1:0] q
);
    (* ASYNC_REG = "TRUE" *) reg [W-1:0] meta;
`ifdef SIM_CDC_STRESS
    reg [W-1:0] prev, late;
    initial prev = 0;
    always @(d) prev <= #1.5 d;              // the value 1.5 ns ago
    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin meta <= 0; q <= 0; late = 0; end
        else begin
            late = $random;
            meta <= (d & ~late) | (prev & late);
            q    <= meta;
        end
`else
    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin meta <= 0; q <= 0; end
        else        begin meta <= d; q <= meta; end
`endif
endmodule
