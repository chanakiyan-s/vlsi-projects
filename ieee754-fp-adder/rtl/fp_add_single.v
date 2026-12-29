`timescale 1ns/1ps
// =============================================================================
// Single-path adder: every operation goes through every step
// -----------------------------------------------------------------------------
//   1 sort | 2 align | 3 add or subtract | 4 normalise | 5 round
// Only the valid bits are reset. Data without a valid bit is never looked at.
// =============================================================================
module fp_add_single #(
    parameter EW = 8,
    parameter FW = 23
)(
    input  wire           clk,
    input  wire           rst_n,
    input  wire           go,
    input  wire           in_valid,
    input  wire [EW+FW:0] a,
    input  wire [EW+FW:0] b,
    input  wire           sub,
    input  wire [2:0]     rm,
    output wire           out_valid,
    output reg  [EW+FW:0] result,
    output reg  [4:0]     flags
);
    reg [5:1] v;
    always @(posedge clk or negedge rst_n)
        if (!rst_n)  v <= 5'b0;
        else if (go) v <= {v[4:1], in_valid};
    assign out_valid = v[5];

    // ------------------------------------------------------------- 1 sort
    wire [EW-1:0] p_exp, p_diff;
    wire [FW:0]   p_big, p_small;
    wire          p_es, p_sign;
    wire [1:0]    p_kind;
    fp_prep #(.EW(EW), .FW(FW)) u_prep (.a(a), .b(b), .sub(sub), .rm(rm),
        .exp(p_exp), .diff(p_diff), .big(p_big), .little(p_small),
        .eff_sub(p_es), .sign(p_sign), .kind(p_kind));

    // Travels along unchanged: sign, rounding mode, kind of result
    reg [5:0]    side1, side2, side3, side4;
    reg [EW-1:0] e1, e2, e3, e4, diff1;
    reg [FW:0]   big1, small1, big2;
    reg          es1, es2;
    always @(posedge clk) if (go) begin
        side1 <= {p_sign, rm, p_kind};  e1 <= p_exp;  diff1 <= p_diff;
        big1  <= p_big;  small1 <= p_small;  es1 <= p_es;
    end

    // ------------------------------------------------------------- 2 align
    wire [FW+3:0] al;
    reg  [FW+3:0] small2;
    fp_align #(.EW(EW), .FW(FW)) u_align (.diff(diff1), .in(small1), .out(al));
    always @(posedge clk) if (go) begin
        side2 <= side1;  e2 <= e1;  big2 <= big1;  small2 <= al;  es2 <= es1;
    end

    // ------------------------------------------------------------- 3 add
    reg [FW+4:0] sum3;                       // one more bit for the carry
    always @(posedge clk) if (go) begin
        side3 <= side2;  e3 <= e2;
        sum3  <= {1'b0, big2, 3'b000} + ({1'b0, small2} ^ {(FW+5){es2}})
                 + {{(FW+4){1'b0}}, es2};    // subtract = invert and add 1
    end

    // ------------------------------------------------------------- 4 normalise
    wire [EW-1:0] n_exp;
    wire [FW+3:0] n_sig;
    reg  [FW+3:0] sig4;
    fp_norm #(.EW(EW), .N(FW+4)) u_norm (.exp_in(e3), .in(sum3[FW+3:0]), .exp_out(n_exp), .out(n_sig));
    always @(posedge clk) if (go) begin
        side4 <= side3;
        if (sum3[FW+4]) begin                // carry: one step right, keep sticky
            e4 <= e3 + 1'b1;  sig4 <= {sum3[FW+4:2], |sum3[1:0]};
        end else begin
            e4 <= n_exp;      sig4 <= n_sig;
        end
    end

    // ------------------------------------------------------------- 5 round
    wire [EW+FW:0] r;
    wire [4:0]     f;
    fp_round #(.EW(EW), .FW(FW)) u_round (.sign(side4[5]), .exp(e4), .sig(sig4),
        .rm(side4[4:2]), .kind(side4[1:0]), .result(r), .flags(f));
    always @(posedge clk) if (go) begin result <= r;  flags <= f; end
endmodule
