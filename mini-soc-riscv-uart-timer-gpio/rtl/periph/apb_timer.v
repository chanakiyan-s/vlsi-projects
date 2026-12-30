`timescale 1ns/1ps
// =============================================================================
// 32-bit down-counting timer with prescaler, one-shot and periodic modes, PWM
// -----------------------------------------------------------------------------
//  Period = (LOAD + 1) x (PRESCALE + 1) clocks.
//  pwm is high while running and COUNT < COMPARE, so the duty cycle is
//  COMPARE / (LOAD + 1).
//  When hardware and software touch the same bit in the same cycle:
//    STATUS : the hardware set beats the software clear (no lost interrupt)
//    EN     : a software write beats the one-shot auto-stop
// =============================================================================
module apb_timer (
    input  wire        clk,
    input  wire        rst_n,
    input  wire [5:0]  wr_sel,         // one-hot register write strobes
    input  wire [31:0] wr_data,
    input  wire [31:0] wr_mask,
    output wire [31:0] ctrl,
    output wire [31:0] prescale,
    output reg  [31:0] load,
    output reg  [31:0] compare,
    output reg  [31:0] count,
    output wire [31:0] status,
    output wire        irq,
    output wire        pwm
);
    localparam CTRL = 0, PRESC = 1, LOADR = 2, CMP = 3, STAT = 5;   // 4 = COUNT, read only

    reg        en, periodic, ie, expired;
    reg [15:0] presc, psc_cnt;

    assign ctrl     = {29'd0, ie, periodic, en};
    assign prescale = {16'd0, presc};
    assign status   = {31'd0, expired};
    assign irq      = expired && ie;
    assign pwm      = en && (count < compare);

    // New value of each CTRL and PRESCALE bit after byte strobes
    wire [31:0] ctrl_w  = (ctrl     & ~wr_mask) | (wr_data & wr_mask);
    wire [31:0] presc_w = (prescale & ~wr_mask) | (wr_data & wr_mask);

    wire tick     = en && (psc_cnt == 16'd0);
    wire expire   = tick && (count == 32'd0);
    wire autostop = expire && !periodic;
    // Writing EN = 1 to a stopped timer (or one stopping right now) starts it
    wire start    = wr_sel[CTRL] && ctrl_w[0] && (!en || autostop);

    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin
            en <= 1'b0; periodic <= 1'b0; ie <= 1'b0;
            presc <= 16'd0; load <= 32'd0; compare <= 32'd0;
        end else begin
            if (wr_sel[CTRL])  {ie, periodic, en} <= ctrl_w[2:0];
            else if (autostop) en <= 1'b0;
            if (wr_sel[PRESC]) presc   <= presc_w[15:0];
            if (wr_sel[LOADR]) load    <= (load    & ~wr_mask) | (wr_data & wr_mask);
            if (wr_sel[CMP])   compare <= (compare & ~wr_mask) | (wr_data & wr_mask);
        end

    // LOAD and PRESCALE are only copied in at a start or a reload, so changing
    // them while the timer runs never cuts the current period short.
    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin
            psc_cnt <= 16'd0; count <= 32'd0;
        end else if (start) begin
            psc_cnt <= presc; count <= load;
        end else if (en) begin
            psc_cnt <= tick ? presc : psc_cnt - 16'd1;
            if (expire)    count <= periodic ? load : 32'd0;
            else if (tick) count <= count - 32'd1;
        end

    always @(posedge clk or negedge rst_n)
        if (!rst_n) expired <= 1'b0;
        else        expired <= expire ||
                               (expired && !(wr_sel[STAT] && wr_data[0] && wr_mask[0]));
endmodule
