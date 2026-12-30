`timescale 1ns/1ps
// =============================================================================
// Joins N streams into one: a FIFO for each input and one round-robin arbiter.
// out_src tells which input a word came from.
// =============================================================================
module stream_merge #(
    parameter N     = 4,
    parameter DW    = 8,
    parameter DEPTH = 4,
    parameter SW    = (N > 1) ? $clog2(N) : 1    // do not override
)(
    input  wire            clk,
    input  wire            rst_n,
    input  wire [N-1:0]    in_valid,
    output wire [N-1:0]    in_ready,
    input  wire [N*DW-1:0] in_data,
    output wire            out_valid,
    input  wire            out_ready,
    output reg  [DW-1:0]   out_data,
    output reg  [SW-1:0]   out_src
);
    wire [N-1:0]    f_valid, gnt;
    wire [N*DW-1:0] f_data;

    genvar g;
    generate
        for (g = 0; g < N; g = g + 1) begin : src
            /* verilator lint_off PINCONNECTEMPTY */
            sync_fifo #(.DW(DW), .DEPTH(DEPTH)) u_fifo (
                .clk(clk), .rst_n(rst_n),
                .in_valid(in_valid[g]), .in_ready(in_ready[g]), .in_data(in_data[g*DW +: DW]),
                .out_valid(f_valid[g]), .out_ready(gnt[g] && out_ready),
                .out_data(f_data[g*DW +: DW]), .level());
            /* verilator lint_on PINCONNECTEMPTY */
        end
    endgenerate

    rr_arbiter #(.N(N)) u_arb (.clk(clk), .rst_n(rst_n), .req(f_valid),
                               .accept(out_ready), .gnt(gnt));

    assign out_valid = |f_valid;
    integer i;
    always @(*) begin
        out_data = 0;
        out_src  = 0;
        for (i = 0; i < N; i = i + 1)
            if (gnt[i]) begin
                out_data = out_data | f_data[i*DW +: DW];
                out_src  = out_src  | i[SW-1:0];
            end
    end
endmodule
