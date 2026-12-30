`timescale 1ns/1ps
// A core for testing the guard. It encrypts correctly with the reference model, but
// misbehaves in one chosen way in the block for which `kind` is not 0.
module faulty_core (
    input wire clk, input wire rst_n,
    input wire [3:0] kind, input wire [5:0] arg, input wire [63:0] junk,
    input wire in_valid, output wire in_ready, input wire [79:0] in_key, input wire [63:0] in_pt,
    output wire out_valid, input wire out_ready, output wire [63:0] out_ct
);
    `include "present_ref.vh"
    // kind: 1 one ciphertext bit wrong   2 arg clocks early   3 arg clocks late   4 no answer
    //       5 random ciphertext          6 last round key sent out   7 one-clock valid pulse, arg clocks early
    //       8 not ready while idle       9 valid while idle  10 plaintext sent out
    //      11 correct encryption of a plaintext in which bit arg is flipped
    reg busy; integer age; reg [63:0] ct;
    wire idle_ok = !busy && rst_n;
    reg [63:0] good; reg [79:0] last;
    // An assign, not always @(*): that would wait for a first change of kind or arg and
    // leave `due` unknown (x) until then.
    wire [31:0] due = (kind == 2) ? 31 - arg : (kind == 3) ? 31 + arg : (kind == 4) ? 1000000 : 31;
    wire normal = busy && (age >= due);
    assign out_valid = normal || (busy && kind == 7 && age == 31 - arg) || (idle_ok && kind == 9);
    assign in_ready  = (idle_ok && kind != 8) || (normal && out_ready);
    assign out_ct    = out_valid ? ct : 64'h0;
    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin busy <= 0; age <= 0; ct <= 0; end
        else begin
            age <= age + 1;
            if (normal && out_ready) busy <= 0;
            if (in_valid && in_ready) begin
                busy <= 1; age <= 0;
                good = ref_enc(in_pt, in_key); last = ref_key_at(in_key, 31);
                case (kind)
                    1: ct <= good ^ (64'h1 << arg);
                    5: ct <= (junk == good) ? ~junk : junk;
                    6: ct <= last[79:16];
                    10: ct <= in_pt;
                    11: ct <= ref_enc(in_pt ^ (64'h1 << arg), in_key);
                    default: ct <= good;
                endcase
            end
        end
endmodule
