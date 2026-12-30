`timescale 1ns/1ps
// =============================================================================
// GPIO port with atomic set/clear and one interrupt per pin
// -----------------------------------------------------------------------------
//  Pins are asynchronous to the clock, so they pass through two flops. A third
//  flop holds the previous value for edge detection.
//  IRQ_TYPE : 1 = edge, 0 = level
//  IRQ_POL  : 1 = rising edge or high level, 0 = falling edge or low level
// =============================================================================
module apb_gpio #(
    parameter integer N = 16                 // number of pins, 1 to 32
)(
    input  wire         clk,
    input  wire         rst_n,
    input  wire [8:0]   wr_sel,              // one-hot register write strobes
    input  wire [N-1:0] wr_data,
    input  wire [N-1:0] wr_mask,
    input  wire [N-1:0] pin_in,
    output reg  [N-1:0] out,
    output reg  [N-1:0] dir,                 // 1 = output, drives the pad enable
    output wire [N-1:0] in_sync,
    output reg  [N-1:0] irq_en,
    output reg  [N-1:0] irq_type,
    output reg  [N-1:0] irq_pol,
    output reg  [N-1:0] irq_stat,
    output wire         irq
);
    localparam DIR = 0, OUT = 1, SET = 3, CLR = 4, IEN = 5, TYP = 6, POL = 7, STAT = 8;

    (* ASYNC_REG = "TRUE" *) reg [N-1:0] meta, sync;
    reg [N-1:0] prev;
    assign in_sync = sync;
    assign irq     = |(irq_stat & irq_en);

    wire [N-1:0] ones  = wr_data & wr_mask;          // bits written as 1
    // Make every pin active-high first, then one rule covers both polarities
    wire [N-1:0] act   = ~(sync ^ irq_pol);
    wire [N-1:0] was   = ~(prev ^ irq_pol);
    wire [N-1:0] event_now = act & ~(was & irq_type);  // edge: active now, not before

    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin meta <= 0; sync <= 0; prev <= 0; end
        else        begin meta <= pin_in; sync <= meta; prev <= sync; end

    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin
            out <= 0; dir <= 0;                        // all pins start as inputs
            irq_en <= 0;
            irq_type <= {N{1'b1}}; irq_pol <= {N{1'b1}};
            irq_stat <= 0;
        end else begin
            if (wr_sel[DIR]) dir      <= (dir      & ~wr_mask) | ones;
            if (wr_sel[IEN]) irq_en   <= (irq_en   & ~wr_mask) | ones;
            if (wr_sel[TYP]) irq_type <= (irq_type & ~wr_mask) | ones;
            if (wr_sel[POL]) irq_pol  <= (irq_pol  & ~wr_mask) | ones;
            if (wr_sel[OUT]) out      <= (out      & ~wr_mask) | ones;
            if (wr_sel[SET]) out      <= out |  ones;
            if (wr_sel[CLR]) out      <= out & ~ones;
            // A new event beats a clear in the same cycle, so none is lost
            irq_stat <= (irq_stat & ~(ones & {N{wr_sel[STAT]}})) | event_now;
        end
endmodule
