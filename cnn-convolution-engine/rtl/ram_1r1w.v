// Simple dual-port RAM: one write port, one registered read port.
// Reading and writing the same address in one clock returns the OLD word.
module ram_1r1w #(
    parameter W = 8,
    parameter D = 16,
    parameter A = (D > 1) ? $clog2(D) : 1
) (
    input  wire         clk,
    input  wire         we,
    input  wire [A-1:0] waddr,
    input  wire [W-1:0] wdata,
    input  wire         re,
    input  wire [A-1:0] raddr,
    output reg  [W-1:0] rdata
);
    reg [W-1:0] mem [0:D-1];

    always @(posedge clk) begin
        if (we) mem[waddr] <= wdata;
        if (re) rdata <= mem[raddr];
    end
endmodule
