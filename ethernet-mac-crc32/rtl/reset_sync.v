`timescale 1ns/1ps
// Reset asserts at once and releases in step with clk, which avoids recovery
// and removal violations when reset goes away.
module reset_sync (
    input  wire clk,
    input  wire arst_n,
    output wire rst_n
);
    (* ASYNC_REG = "TRUE" *) reg [1:0] r;
    always @(posedge clk or negedge arst_n)
        if (!arst_n) r <= 2'b00;
        else         r <= {r[0], 1'b1};
    assign rst_n = r[1];
endmodule
