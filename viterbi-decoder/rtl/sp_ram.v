// Single-port RAM: one write or one read per clock. The read data register
// holds its value when there is no read.
module sp_ram #(
    parameter W  = 64,
    parameter N  = 64,
    parameter AW = $clog2(N)
) (
    input  wire          clk,
    input  wire          en,
    input  wire          we,
    input  wire [AW-1:0] addr,
    input  wire [W-1:0]  din,
    output reg  [W-1:0]  dout
);
    reg [W-1:0] mem [0:N-1];
    always @(posedge clk)
        if (en) begin
            if (we) mem[addr] <= din;
            else    dout      <= mem[addr];
        end
endmodule
