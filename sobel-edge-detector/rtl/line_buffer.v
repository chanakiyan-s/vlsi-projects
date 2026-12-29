// One image line of storage. A single port: each access reads the old pixel of
// a column and, if we = 1, replaces it with a new one ("read first").
// The read is registered, so FPGA and ASIC tools can use a block RAM.
module line_buffer #(parameter DW = 8, DEPTH = 640, AW = 10) (
    input  wire          clk, en, we,
    input  wire [AW-1:0] addr,
    input  wire [DW-1:0] din,
    output reg  [DW-1:0] dout
);
    reg [DW-1:0] mem [0:DEPTH-1];
    always @(posedge clk) if (en) begin
        dout <= mem[addr];
        if (we) mem[addr] <= din;
    end
endmodule
