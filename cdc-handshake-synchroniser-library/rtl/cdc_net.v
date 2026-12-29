`timescale 1ns/1ps
// A plain wire with a name. Buses that cross without a synchroniser per bit go
// through this module, so that timing constraints can find them by name and the
// testbench can replace the wire with a slow, skewed one.
//  GRAY = 0  data held stable by a handshake
//  GRAY = 1  Gray-coded bus, the skew between the bits matters
(* keep_hierarchy = "yes" *)
module cdc_net #(
    parameter W = 1,
    /* verilator lint_off UNUSEDPARAM */
    parameter GRAY = 0          // read by the simulation model and by people
    /* verilator lint_on UNUSEDPARAM */
)(
    input  wire [W-1:0] i,
    output wire [W-1:0] o
);
    assign o = i;
endmodule
