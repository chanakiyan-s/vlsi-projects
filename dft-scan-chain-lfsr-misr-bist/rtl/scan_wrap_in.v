// Input wrapper cell. In test mode the core sees the scanned value q and not
// the pin, so a pattern can control every input of the core.
//   tm   = 1 : test mode, core input comes from q
//   hold = 1 : BIST, the pin is unknown, so capture must not look at it
module scan_wrap_in (
    input  wire clk,
    input  wire rst_n,
    input  wire pin,
    input  wire si,
    input  wire se,
    input  wire tm,
    input  wire hold,
    output reg  q,
    output wire to_core
);
    assign to_core = tm ? q : pin;
    always @(posedge clk or negedge rst_n)
        if (!rst_n)    q <= 1'b0;
        else if (se)   q <= si;
        else if (!hold) q <= pin;
endmodule
