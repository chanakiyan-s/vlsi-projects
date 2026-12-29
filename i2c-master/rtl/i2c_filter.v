// Synchroniser and glitch filter for one I2C line.
// The output changes only after FILTER equal samples in a row, so any pulse
// that covers fewer than FILTER clock edges is ignored.
module i2c_filter #(parameter integer FILTER = 3) (
    input  wire clk, rst_n,
    input  wire line_i,     // raw, asynchronous pin
    output reg  line_o      // clean, synchronous copy
);
    localparam [31:0] LAST32 = FILTER - 1;
    localparam [3:0]  LAST   = LAST32[3:0];
    reg       meta, sync;
    reg [3:0] cnt;
    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin
            {meta, sync, line_o} <= 3'b111;          // an idle bus is high
            cnt <= 4'd0;
        end else begin
            meta <= line_i;
            sync <= meta;
            if (sync == line_o)                cnt <= 4'd0;
            else if (cnt == LAST)    begin line_o <= sync; cnt <= 4'd0; end
            else                               cnt <= cnt + 4'd1;
        end
endmodule
