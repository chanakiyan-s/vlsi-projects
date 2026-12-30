`timescale 1ns/1ps
// WRONG ON PURPOSE. The classic crossing mistakes, used only by tb_lessons.v and
// by the structural checker tools/cdc_check.py, which must flag every one of them.

// Mistake 1: a two-flop synchroniser on every bit of a binary bus.
module naive_bus #(parameter W = 8) (input wire s_clk, input wire [W-1:0] s_bus,
                                     input wire d_clk, input wire d_rst_n, output wire [W-1:0] d_bus);
    reg [W-1:0] r; always @(posedge s_clk) r <= s_bus;
    cdc_sync #(.W(W)) u (.clk(d_clk), .rst_n(d_rst_n), .d(r), .q(d_bus));
endmodule

// Mistake 2: a short pulse sent straight into a synchroniser.
module naive_pulse (input wire s_clk, input wire s_pulse, input wire d_clk, input wire d_rst_n, output wire d_pulse);
    reg r; always @(posedge s_clk) r <= s_pulse;
    wire q; reg q1;
    cdc_sync u (.clk(d_clk), .rst_n(d_rst_n), .d(r), .q(q));
    always @(posedge d_clk or negedge d_rst_n) if (!d_rst_n) q1 <= 1'b0; else q1 <= q;
    assign d_pulse = q & ~q1;
endmodule

// Mistake 3: logic between the last source flop and the synchroniser. a and b
// always change together, so a ^ b should be 0 for ever, but one wire is slower.
module naive_glitch (input wire s_clk, input wire s_rst_n, input wire s_en, input wire d_clk, input wire d_rst_n, output wire d_err);
    reg a, b;
    always @(posedge s_clk or negedge s_rst_n)
        if (!s_rst_n) begin a <= 1'b0; b <= 1'b0; end
        else if (s_en) begin a <= ~a; b <= ~b; end
    wire [1:0] w;
    cdc_net #(.W(2), .GRAY(1)) u_net (.i({b, a}), .o(w));
    cdc_sync u (.clk(d_clk), .rst_n(d_rst_n), .d(w[0] ^ w[1]), .q(d_err));
endmodule

// Mistake 4: related control bits through separate synchronisers. The source
// always has exactly one of the two set. The destination may see both or none.
module naive_onehot (input wire s_clk, input wire s_rst_n, input wire s_sel, input wire d_clk, input wire d_rst_n,
                     output wire d_a, output wire d_b, output wire d_wrong);
    reg a, b;
    always @(posedge s_clk or negedge s_rst_n)
        if (!s_rst_n) begin a <= 1'b1; b <= 1'b0; end
        else          begin a <= ~s_sel; b <= s_sel; end
    cdc_sync u_a (.clk(d_clk), .rst_n(d_rst_n), .d(a), .q(d_a));
    cdc_sync u_b (.clk(d_clk), .rst_n(d_rst_n), .d(b), .q(d_b));
    assign d_wrong = ~(d_a ^ d_b);
endmodule

// Mistake 5: no synchroniser at all, a bus captured whenever it is convenient.
module naive_direct #(parameter W = 8) (input wire s_clk, input wire [W-1:0] s_bus, input wire d_clk, output reg [W-1:0] d_bus);
    reg [W-1:0] r; always @(posedge s_clk) r <= s_bus;
    always @(posedge d_clk) d_bus <= r;
endmodule

// Mistake 6: one signal through two synchronisers. The copies can differ for a cycle.
module naive_twice (input wire s_clk, input wire s_sig, input wire d_clk, input wire d_rst_n, output wire d_1, output wire d_2);
    reg r; always @(posedge s_clk) r <= s_sig;
    cdc_sync u_1 (.clk(d_clk), .rst_n(d_rst_n), .d(r), .q(d_1));
    cdc_sync u_2 (.clk(d_clk), .rst_n(d_rst_n), .d(r), .q(d_2));
endmodule
