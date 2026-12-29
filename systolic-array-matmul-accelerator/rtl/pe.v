`timescale 1ns/1ps
// =============================================================================
// Processing Element (PE) for an output-stationary systolic array
// -----------------------------------------------------------------------------
// Each PE:
//   * multiplies the operand arriving from the left (a_in) with the operand
//     arriving from the top (b_in)
//   * accumulates the product into a local accumulator (output-stationary)
//   * forwards a_in to the right neighbour and b_in to the bottom neighbour
//     through pipeline registers (1-cycle hop)
// =============================================================================
module pe #(
    parameter DW  = 8,    // operand width (signed)
    parameter ACW = 32    // accumulator width
)(
    input  wire                  clk,
    input  wire                  rst_n,
    input  wire                  clr,      // synchronous clear of accumulator
    input  wire                  en,       // compute enable
    input  wire signed [DW-1:0]  a_in,
    input  wire signed [DW-1:0]  b_in,
    output reg  signed [DW-1:0]  a_out,
    output reg  signed [DW-1:0]  b_out,
    output reg  signed [ACW-1:0] acc
);
    wire signed [2*DW-1:0] prod = a_in * b_in;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            a_out <= {DW{1'b0}};
            b_out <= {DW{1'b0}};
            acc   <= {ACW{1'b0}};
        end else if (clr) begin
            a_out <= {DW{1'b0}};
            b_out <= {DW{1'b0}};
            acc   <= {ACW{1'b0}};
        end else if (en) begin
            a_out <= a_in;
            b_out <= b_in;
            acc   <= acc + {{(ACW-2*DW){prod[2*DW-1]}}, prod};
        end
    end
endmodule
