// Architectural registers. Written only at commit, so they always hold a precise state.
module regfile (
    input  wire        clk,
    input  wire        rst,
    input  wire        we,
    input  wire [4:0]  wa,
    input  wire [31:0] wd,
    input  wire [4:0]  ra1,
    input  wire [4:0]  ra2,
    output wire [31:0] rd1,
    output wire [31:0] rd2
);
    reg [31:0] x [0:31];
    integer i;
    // x0 is never written: the decoder clears wr_rd for it
    always @(posedge clk)
        if (rst) for (i = 0; i < 32; i = i + 1) x[i] <= 32'd0;
        else if (we) x[wa] <= wd;
    assign rd1 = x[ra1];
    assign rd2 = x[ra2];
endmodule
