// Watches the filtered bus and decides whether a new START is allowed.
//   busy : a START was seen and no STOP has followed yet (from any master)
//   free : not busy, and both lines have been high for the bus-free time tBUF
module i2c_bus_monitor (
    input  wire        clk, rst_n,
    input  wire        scl, sda,        // filtered lines
    input  wire [15:0] t_buf,           // bus-free time in clocks
    input  wire [23:0] timeout,         // both lines high this long = idle (0: off)
    output reg         busy,
    output wire        free
);
    reg scl_q, sda_q;
    reg [23:0] high_cnt;                // clocks with both lines high, saturating

    // SDA may only move while SCL is high to signal START or STOP
    wire start_seen = scl && scl_q &&  sda_q && !sda;
    wire stop_seen  = scl && scl_q && !sda_q &&  sda;

    assign free = !busy && (high_cnt >= {8'd0, t_buf});

    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin
            scl_q <= 1'b1; sda_q <= 1'b1; busy <= 1'b0; high_cnt <= 24'd0;
        end else begin
            scl_q <= scl;
            sda_q <= sda;
            if (!(scl && sda))     high_cnt <= 24'd0;
            else if (!(&high_cnt)) high_cnt <= high_cnt + 24'd1;

            if (start_seen)        busy <= 1'b1;
            else if (stop_seen)    busy <= 1'b0;
            // A master that vanished never sends its STOP. Do not wait for ever.
            else if (timeout != 24'd0 && high_cnt >= timeout) busy <= 1'b0;
        end
endmodule
