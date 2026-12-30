`timescale 1ns/1ps
// Predicts every output of a block cipher with a valid/ready interface on every clock.
//   LAT : clock edges from the accepting edge until out_valid is high
//   BB  : 1 if a new block may enter in the clock the old one leaves
// Compares at each rising edge, using the values from just before the edge.
module stream_model #(parameter LAT = 31, parameter BB = 1) (
    input wire clk, input wire rst_n, input wire check,
    input wire in_valid, input wire in_ready, input wire [79:0] in_key, input wire [63:0] in_pt,
    input wire out_valid, input wire out_ready, input wire [63:0] out_ct
);
    `include "present_ref.vh"
    reg        busy = 0;
    integer    age = 0, errors = 0, checks = 0, blocks = 0, stalls = 0, b2b = 0;
    reg [63:0] ct = 0;
    wire        x_valid = busy && (age >= LAT);
    wire        x_ready = !busy || (BB && x_valid && out_ready);
    wire [63:0] x_ct    = x_valid ? ct : 64'h0;

    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin busy <= 0; age <= 0; end
        else begin
            if (check) begin
                checks = checks + 3;
                if (in_ready !== x_ready || out_valid !== x_valid || out_ct !== x_ct) begin
                    errors = errors + 1;
                    if (errors <= 5) $display("  [ERR] %m t=%0t ready %b/%b valid %b/%b ct %h/%h (got/expected)",
                        $time, in_ready, x_ready, out_valid, x_valid, out_ct, x_ct);
                end
            end
            age <= age + 1;
            if (x_valid && !out_ready) stalls = stalls + 1;
            if (x_valid && out_ready) begin busy <= 0; blocks = blocks + 1; end
            if (in_valid && x_ready) begin
                if (busy) b2b = b2b + 1;
                busy <= 1; age <= 0; ct <= ref_enc(in_pt, in_key);
            end
        end
endmodule
