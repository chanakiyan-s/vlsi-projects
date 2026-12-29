`timescale 1ns/1ps
// =============================================================================
// Dual-path adder: two short paths instead of one long one
// -----------------------------------------------------------------------------
// A long alignment shift and a long normalisation shift are never both needed:
//   NEAR  subtracting, exponents differ by 0 or 1: many leading bits can cancel,
//         but the alignment is at most one place
//   FAR   everything else: alignment by any distance, but the result needs at
//         most one place of normalisation
//
//   1 sort | 2 NEAR subtract | 3 NEAR normalise   | 4 round
//          |   FAR  align    |   FAR  add, adjust |
// =============================================================================
module fp_add_dual #(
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
    reg [4:1] v;
    always @(posedge clk or negedge rst_n)
        if (!rst_n)  v <= 4'b0;
        else if (go) v <= {v[3:1], in_valid};
    assign out_valid = v[4];

    // ------------------------------------------------------------- 1 sort
    wire [EW-1:0] p_exp, p_diff;
    wire [FW:0]   p_big, p_small;
    wire          p_es, p_sign;
    wire [1:0]    p_kind;
    fp_prep #(.EW(EW), .FW(FW)) u_prep (.a(a), .b(b), .sub(sub), .rm(rm),
        .exp(p_exp), .diff(p_diff), .big(p_big), .little(p_small),
        .eff_sub(p_es), .sign(p_sign), .kind(p_kind));

    // Travels along unchanged: sign, rounding mode, kind of result
    reg [5:0]    side1, side2, side3;
    reg [EW-1:0] e1, e2, e3, diff1;
    reg [FW:0]   big1, small1, big2;
    reg          es1, es2, near2;
    always @(posedge clk) if (go) begin
        side1 <= {p_sign, rm, p_kind};  e1 <= p_exp;  diff1 <= p_diff;
        big1  <= p_big;  small1 <= p_small;  es1 <= p_es;
    end

    // ------------------------------------------------------------- 2
    wire [FW+3:0] al;
    reg  [FW+3:0] small2;                    // FAR
    reg  [FW+1:0] dif2;                      // NEAR, one bit below the significand
    fp_align #(.EW(EW), .FW(FW)) u_align (.diff(diff1), .in(small1), .out(al));
    always @(posedge clk) if (go) begin
        side2  <= side1;  e2 <= e1;  big2 <= big1;  es2 <= es1;
        near2  <= es1 && !(|diff1[EW-1:1]);
        small2 <= al;
        dif2   <= {big1, 1'b0} - (diff1[0] ? {1'b0, small1} : {small1, 1'b0});
    end

    // ------------------------------------------------------------- 3
    wire [EW-1:0] n_exp;
    wire [FW+1:0] n_sig;
    fp_norm #(.EW(EW), .N(FW+2)) u_norm (.exp_in(e2), .in(dif2), .exp_out(n_exp), .out(n_sig));

    wire [FW+4:0] sum = {1'b0, big2, 3'b000} + ({1'b0, small2} ^ {(FW+5){es2}})
                        + {{(FW+4){1'b0}}, es2};
    reg  [FW+3:0] sig3;
    always @(posedge clk) if (go) begin
        side3 <= side2;
        if (near2) begin                     // exact so far: round and sticky are 0
            e3 <= n_exp;      sig3 <= {n_sig, 2'b00};
        end else if (sum[FW+4]) begin        // carry: one step right, keep sticky
            e3 <= e2 + 1'b1;  sig3 <= {sum[FW+4:2], |sum[1:0]};
        end else if (es2 && !sum[FW+3]) begin // borrow: one step left
            e3 <= e2 - 1'b1;  sig3 <= {sum[FW+2:0], 1'b0};
        end else begin
            e3 <= e2;         sig3 <= sum[FW+3:0];
        end
    end

    // ------------------------------------------------------------- 4 round
    wire [EW+FW:0] r;
    wire [4:0]     f;
    fp_round #(.EW(EW), .FW(FW)) u_round (.sign(side3[5]), .exp(e3), .sig(sig3),
        .rm(side3[4:2]), .kind(side3[1:0]), .result(r), .flags(f));
    always @(posedge clk) if (go) begin result <= r;  flags <= f; end
endmodule
