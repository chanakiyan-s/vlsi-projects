`timescale 1ns/1ps
// Will a conditional branch be taken?
//   PRED = 0  bimodal    : one counter per branch address
//   PRED = 1  gshare     : counter chosen by address XOR recent branch history
//   PRED = 2  tournament : both, plus a chooser that learns which one to trust
module bp_direction #(
    parameter PRED   = 2,
    parameter BHT_AW = 8,               // 2**BHT_AW counters in each table
    parameter GHR_W  = 8                // history length, 1 .. BHT_AW
) (
    input  wire              clk,
    input  wire              rst_n,
    // prediction
    input  wire [BHT_AW-1:0] p_pc,      // word address, low bits
    input  wire [GHR_W-1:0]  p_ghr,
    output wire              p_taken,
    output wire              p_bim,     // what each component said; travels with
    output wire              p_gsh,     // the instruction to train the chooser
    // training, one resolved conditional branch per clock
    input  wire              u_valid,
    input  wire [BHT_AW-1:0] u_pc,
    input  wire [GHR_W-1:0]  u_ghr,     // history that was used for the prediction
    input  wire              u_taken,
    input  wire              u_bim,
    input  wire              u_gsh
);
    // A short history is lined up with the TOP index bits. The low address bits
    // differ most between neighbouring branches, so they are left alone.
    function [BHT_AW-1:0] hash(input [BHT_AW-1:0] pc, input [GHR_W-1:0] h);
        reg [BHT_AW-1:0] x;
        begin
            x = {BHT_AW{1'b0}};
            x[BHT_AW-1 -: GHR_W] = h;
            hash = pc ^ x;
        end
    endfunction

    generate
        if (PRED != 1) begin : g_bim
            bp_counter_table #(.AW(BHT_AW)) u_bim_table (.clk(clk), .rst_n(rst_n),
                .raddr(p_pc), .yes(p_bim), .we(u_valid), .waddr(u_pc), .up(u_taken));
        end else begin : g_no_bim
            assign p_bim = 1'b0;
        end
        if (PRED != 0) begin : g_gsh
            bp_counter_table #(.AW(BHT_AW)) u_gsh_table (.clk(clk), .rst_n(rst_n),
                .raddr(hash(p_pc, p_ghr)), .yes(p_gsh),
                .we(u_valid), .waddr(hash(u_pc, u_ghr)), .up(u_taken));
        end else begin : g_no_gsh
            assign p_gsh = 1'b0;
        end
        if (PRED == 2) begin : g_cho
            wire use_gsh;
            // Only a disagreement says anything about who is better.
            bp_counter_table #(.AW(BHT_AW)) u_cho_table (.clk(clk), .rst_n(rst_n),
                .raddr(p_pc), .yes(use_gsh),
                .we(u_valid && (u_bim != u_gsh)), .waddr(u_pc), .up(u_gsh == u_taken));
            assign p_taken = use_gsh ? p_gsh : p_bim;
        end else begin : g_no_cho
            assign p_taken = (PRED == 1) ? p_gsh : p_bim;
            wire unused = &{1'b0, u_bim, u_gsh};
        end
        if (PRED == 0) begin : g_unused
            wire unused = &{1'b0, p_ghr, u_ghr, hash(p_pc, p_ghr)};
        end
    endgenerate
endmodule
