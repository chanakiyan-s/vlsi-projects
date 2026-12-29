`timescale 1ns/1ps
// =============================================================================
// Programmable clock divider: divide by div_int + div_frac / 2**FW
// -----------------------------------------------------------------------------
//  * Every output period is a whole number of input clocks (len) and has a 50%
//    duty cycle, for odd len too.
//  * Fractional ratios mix periods of div_int and div_int+1 clocks.
//  * div_int = 1 passes the input clock through. div_int = 0 stops the output low.
//  * A new setting is stored at once but starts only at the next period boundary,
//    so changing the ratio never cuts a pulse short.
//
// The output is the OR of three signals, and no two of them switch together:
//    pos  posedge flop, high for floor(len/2) clocks
//    neg  negedge flop, copy of pos half a clock later (odd len only)
//    byp  gated input clock (len = 1 only)
// =============================================================================
module clkdiv #(
    parameter W       = 8,          // bits in the whole part
    parameter FW      = 4,          // bits in the fraction
    parameter RST_DIV = 1           // ratio after reset
)(
    input  wire          clk,
    input  wire          rst_n,     // release must be synchronous to clk
    input  wire          div_load,  // one-clock strobe
    input  wire [W-1:0]  div_int,
    input  wire [FW-1:0] div_frac,
    output reg           div_busy,  // a stored setting has not started yet
    output reg           tick,      // high in the first clk cycle of each period
    output wire          clk_o
);
    reg           run;
    reg  [W-1:0]  new_int,  cur_int;
    reg  [FW-1:0] new_frac, cur_frac, acc;
    reg  [W-1:0]  rem;              // clocks left in this period after this one
    reg  [W-1:0]  lo;               // ceil(len/2): pos falls when rem reaches it
    reg           odd, pos, neg;

    // ------------------------------------------------ choose the next period
    wire          wrap   = run && (rem == 0);
    wire [W-1:0]  u_int  = div_busy ? new_int  : cur_int;
    wire [FW-1:0] u_frac = div_busy ? new_frac : cur_frac;
    wire [FW-1:0] u_acc  = div_busy ? {FW{1'b0}} : acc;
    wire          carry;
    wire [FW-1:0] acc_n;
    assign {carry, acc_n} = {1'b0, u_acc} + {1'b0, u_frac};

    wire          stop   = (u_int == 0);
    wire [W:0]    len_n  = {1'b0, u_int} + {{W{1'b0}}, carry};
    wire          one_n  = !stop && (len_n == 1);
    wire [W:0]    rem_n  = len_n - 1'b1;
    wire [W:0]    lo_n   = (len_n >> 1) + {{W{1'b0}}, len_n[0]};

    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin
            run <= 1'b0; div_busy <= 1'b0; tick <= 1'b0;
            new_int <= 0; new_frac <= 0;
            cur_int <= RST_DIV[W-1:0]; cur_frac <= 0; acc <= 0;
            rem <= 0; lo <= 0; odd <= 1'b0; pos <= 1'b0;
        end else begin
            run  <= 1'b1;
            tick <= wrap && !stop;
            if (wrap) begin
                cur_int  <= u_int;
                cur_frac <= u_frac;
                acc      <= acc_n;
                rem      <= stop ? {W{1'b0}} : rem_n[W-1:0];
                lo       <= lo_n[W-1:0];
                odd      <= len_n[0];
                pos      <= !stop && !one_n;
                div_busy <= 1'b0;
            end else if (run) begin
                rem <= rem - 1'b1;
                if (rem == lo) pos <= 1'b0;
            end
            if (div_load) begin             // wins over the clear above
                new_int  <= div_int;
                new_frac <= div_frac;
                div_busy <= 1'b1;
            end
        end

    // Stretches the high time by half a clock when len is odd
    always @(negedge clk or negedge rst_n)
        if (!rst_n) neg <= 1'b0;
        else        neg <= pos && odd;

    wire byp;
    icg              u_byp (.clk(clk), .en(wrap && one_n), .gclk(byp));
    clk_or #(.N(3))  u_or  (.a({byp, neg, pos}), .y(clk_o));
endmodule
