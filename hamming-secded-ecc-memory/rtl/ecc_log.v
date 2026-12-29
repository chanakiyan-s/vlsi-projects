`timescale 1ns/1ps
// =============================================================================
// Error log: two saturating counters and the details of the most important error.
// The first correctable error is kept until software clears the log, but the first
// uncorrectable error replaces it.
// =============================================================================
module ecc_log #(
    parameter AW   = 8,
    parameter CW   = 7,
    parameter CNTW = 16
)(
    input  wire            clk,
    input  wire            rst_n,
    input  wire            clr,
    input  wire            ce,
    input  wire            ue,
    input  wire            scrub,        // found by the scrubber, not by a user
    input  wire [AW-1:0]   addr,
    input  wire [CW-1:0]   synd,
    input  wire [CNTW-1:0] ce_limit,     // 0 = never raise irq_ce
    output reg  [CNTW-1:0] ce_count,
    output reg  [CNTW-1:0] ue_count,
    output reg             log_valid,
    output reg             log_ue,
    output reg             log_scrub,
    output reg  [AW-1:0]   log_addr,
    output reg  [CW-1:0]   log_synd,
    output wire            irq_ce,
    output wire            irq_ue
);
    assign irq_ce = ce_limit != 0 && ce_count >= ce_limit;
    assign irq_ue = ue_count != 0;

    // An error in the same clock as `clr` belongs to the new log: it is not lost.
    wire [CNTW-1:0] ce_base = clr ? {CNTW{1'b0}} : ce_count;
    wire [CNTW-1:0] ue_base = clr ? {CNTW{1'b0}} : ue_count;
    wire            have    = log_valid && !clr;
    wire            have_ue = have && log_ue;

    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin
            ce_count <= 0; ue_count <= 0;
            log_valid <= 1'b0; log_ue <= 1'b0; log_scrub <= 1'b0;
            log_addr <= 0; log_synd <= 0;
        end else begin
            ce_count <= ce_base + {{CNTW-1{1'b0}}, ce && !(&ce_base)};
            ue_count <= ue_base + {{CNTW-1{1'b0}}, ue && !(&ue_base)};
            if ((ce && !have) || (ue && !have_ue)) begin
                log_valid <= 1'b1; log_ue <= ue; log_scrub <= scrub;
                log_addr <= addr;  log_synd <= synd;
            end else if (clr) begin
                log_valid <= 1'b0; log_ue <= 1'b0; log_scrub <= 1'b0;
                log_addr <= 0; log_synd <= 0;
            end
        end
endmodule
