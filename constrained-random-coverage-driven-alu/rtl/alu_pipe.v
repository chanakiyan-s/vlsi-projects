// Three-stage ALU with valid/ready handshakes, flags and an accumulator.
//
//   R1 operands --EX1--> R2 raw result --EX2--> R3 final result and flags (outputs)
//
// EX1: adder, logic, shifter, counters, multiplier array. Carry flag.
// EX2: saturation, product half, N, Z and V flags, accumulator, sticky Q flag.
//
// in_use_acc replaces operand a by the last result written to the accumulator.
// If that result is still in R2, the new operation waits one clock (interlock).
module alu_pipe #(
    parameter W = 32,                      // 8, 16, 32 or 64
    parameter TW = 4                       // tag width
)(
    input  wire          clk,
    input  wire          rst_n,
    input  wire          in_valid,
    output wire          in_ready,
    input  wire [4:0]    in_op,
    input  wire [W-1:0]  in_a,
    input  wire [W-1:0]  in_b,
    input  wire          in_use_acc,
    input  wire [TW-1:0] in_tag,
    output wire          out_valid,
    input  wire          out_ready,
    output wire [W-1:0]  out_res,
    output wire [3:0]    out_flags,        // {N, Z, C, V}
    output wire          out_err,
    output wire [TW-1:0] out_tag,
    input  wire          q_clr,            // clears q; a new saturation wins
    output wire          q                 // sticky: some operation has saturated
);
    localparam [4:0]
        OP_ADD  = 5'd0,  OP_ADC  = 5'd1,  OP_SUB  = 5'd2,  OP_SBC  = 5'd3,
        OP_CMP  = 5'd4,  OP_SADD = 5'd5,  OP_SSUB = 5'd6,  OP_UADD = 5'd7,
        OP_USUB = 5'd8,  OP_AND  = 5'd9,  OP_OR   = 5'd10, OP_XOR  = 5'd11,
        OP_ANDN = 5'd12, OP_SLL  = 5'd13, OP_SRL  = 5'd14, OP_SRA  = 5'd15,
        OP_ROR  = 5'd16, OP_SLT  = 5'd17, OP_SLTU = 5'd18, OP_MIN  = 5'd19,
        OP_MAX  = 5'd20, OP_MINU = 5'd21, OP_MAXU = 5'd22, OP_CLZ  = 5'd23,
        OP_POPC = 5'd24, OP_ABS  = 5'd25, OP_MUL  = 5'd26, OP_MULH = 5'd27,
        OP_MULHU = 5'd28;                  // 29, 30, 31 are illegal

    localparam [W-1:0] ZERO = {W{1'b0}};
    localparam [W-1:0] SMAX = {1'b0, {(W-1){1'b1}}};
    localparam [W-1:0] SMIN = {1'b1, {(W-1){1'b0}}};

    // ---------------------------------------------------------------- R1
    reg          r1_v, r1_use_acc;
    reg [4:0]    r1_op;
    reg [W-1:0]  r1_a, r1_b;
    reg [TW-1:0] r1_tag;

    reg          r2_v, r3_v;
    reg          r2_wr_acc;
    wire r3_free = ~r3_v | out_ready;
    wire r2_free = ~r2_v | r3_free;
    wire hazard  = r1_use_acc & r2_v & r2_wr_acc;
    wire r1_go   = r1_v & ~hazard & r2_free;
    assign in_ready = ~r1_v | r1_go;

    always @(posedge clk or negedge rst_n)
        if (!rst_n)        r1_v <= 1'b0;
        else if (in_ready) r1_v <= in_valid;

    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin
            r1_op <= 5'd0; r1_a <= ZERO; r1_b <= ZERO; r1_use_acc <= 1'b0; r1_tag <= {TW{1'b0}};
        end else if (in_ready & in_valid) begin
            r1_op <= in_op; r1_a <= in_a; r1_b <= in_b; r1_use_acc <= in_use_acc; r1_tag <= in_tag;
        end

    // ---------------------------------------------------------------- EX1
    reg  [W-1:0] acc;
    reg          c_flag;                   // carry after the operation that left R1 last
    wire [W-1:0] a = r1_use_acc ? acc : r1_a;
    wire [W-1:0] b = r1_b;

    wire legal    = (r1_op <= OP_MULHU);
    wire is_abs   = (r1_op == OP_ABS);
    wire is_addlk = (r1_op == OP_ADD) | (r1_op == OP_ADC) | (r1_op == OP_SADD) | (r1_op == OP_UADD);
    wire sub      = ~is_addlk;             // every other user of the adder subtracts
    wire cin      = ((r1_op == OP_ADC) | (r1_op == OP_SBC)) ? c_flag : sub;

    wire [W-1:0] x = is_abs ? ZERO : a;
    wire [W-1:0] y = (is_abs ? a : b) ^ {W{sub}};
    wire [W-1:0] sum;
    wire         cout;
    assign {cout, sum} = {1'b0, x} + {1'b0, y} + {{W{1'b0}}, cin};
    wire ovf = (x[W-1] == y[W-1]) & (sum[W-1] != x[W-1]);
    wire lt_s = sum[W-1] ^ ovf;            // a < b, signed   (after a - b)
    wire lt_u = ~cout;                     // a < b, unsigned (after a - b)

    wire [W-1:0] sh_y, clz, ones;
    wire         sh_c;
    alu_shift #(.W(W)) u_shift (
        .a(a), .amt(b[7:0]), .left(r1_op == OP_SLL), .arith(r1_op == OP_SRA),
        .rotate(r1_op == OP_ROR), .y(sh_y), .carry(sh_c));
    alu_count #(.W(W)) u_count (.a(a), .clz(clz), .ones(ones));

    // One signed (W+1)-bit multiplier serves signed and unsigned products.
    wire mul_s = (r1_op != OP_MULHU);
    wire signed [W:0]     ma = {mul_s & a[W-1], a};
    wire signed [W:0]     mb = {mul_s & b[W-1], b};
    wire signed [2*W+1:0] prod = ma * mb;

    reg [W-1:0] res1;
    reg         c1, v1, wr_v1, sat1;
    reg [W-1:0] lim1;                      // value to use if the result saturates
    always @* begin
        res1  = sum;
        c1    = c_flag;
        v1    = 1'b0;
        wr_v1 = 1'b0;
        sat1  = 1'b0;
        lim1  = ZERO;
        case (r1_op)
            OP_ADD, OP_ADC, OP_SUB, OP_SBC, OP_CMP: begin c1 = cout; v1 = ovf; wr_v1 = 1'b1; end
            OP_SADD, OP_SSUB: begin
                sat1 = ovf; v1 = ovf; wr_v1 = 1'b1;
                lim1 = a[W-1] ? SMIN : SMAX;
            end
            OP_UADD: begin sat1 = cout;  v1 = cout;  wr_v1 = 1'b1; lim1 = {W{1'b1}}; end
            OP_USUB: begin sat1 = ~cout; v1 = ~cout; wr_v1 = 1'b1; lim1 = ZERO;      end
            OP_AND:  res1 = a & b;
            OP_OR:   res1 = a | b;
            OP_XOR:  res1 = a ^ b;
            OP_ANDN: res1 = a & ~b;
            OP_SLL, OP_SRL, OP_SRA, OP_ROR: begin
                res1 = sh_y;
                if (b[7:0] != 8'd0) c1 = sh_c;
            end
            OP_SLT:  res1 = {{(W-1){1'b0}}, lt_s};
            OP_SLTU: res1 = {{(W-1){1'b0}}, lt_u};
            OP_MIN:  res1 = lt_s ? a : b;
            OP_MAX:  res1 = lt_s ? b : a;
            OP_MINU: res1 = lt_u ? a : b;
            OP_MAXU: res1 = lt_u ? b : a;
            OP_CLZ:  res1 = clz;
            OP_POPC: res1 = ones;
            OP_ABS:  begin res1 = a[W-1] ? sum : a; v1 = ovf; wr_v1 = 1'b1; end
            default: res1 = ZERO;          // multiplies use r2_prod; illegal gives 0
        endcase
    end

    // ---------------------------------------------------------------- R2
    reg [W-1:0]   r2_res, r2_lim;
    reg [2*W-1:0] r2_prod;
    reg           r2_c, r2_vf, r2_wr_v, r2_sat, r2_legal, r2_mul_lo, r2_mul_hi;
    reg [TW-1:0]  r2_tag;
    wire          r2_go = r2_v & r3_free;
    wire          unused = &{1'b0, prod[2*W+1:2*W]};

    always @(posedge clk or negedge rst_n)
        if (!rst_n)       r2_v <= 1'b0;
        else if (r2_free) r2_v <= r1_go;

    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin
            r2_res <= ZERO; r2_lim <= ZERO; r2_prod <= {(2*W){1'b0}};
            r2_c <= 1'b0; r2_vf <= 1'b0; r2_wr_v <= 1'b0; r2_sat <= 1'b0; r2_legal <= 1'b0;
            r2_mul_lo <= 1'b0; r2_mul_hi <= 1'b0; r2_wr_acc <= 1'b0; r2_tag <= {TW{1'b0}};
            c_flag <= 1'b0;
        end else if (r1_go) begin
            r2_res <= res1; r2_lim <= lim1; r2_prod <= prod[2*W-1:0];
            r2_c <= c1; r2_vf <= v1; r2_wr_v <= wr_v1; r2_sat <= sat1; r2_legal <= legal;
            r2_mul_lo <= (r1_op == OP_MUL);
            r2_mul_hi <= (r1_op == OP_MULH) | (r1_op == OP_MULHU);
            r2_wr_acc <= legal & (r1_op != OP_CMP);
            r2_tag <= r1_tag;
            c_flag <= c1;
        end

    // ---------------------------------------------------------------- EX2
    // The low product overflows if the high half is not a copy of the low sign bit.
    wire mul_ovf = (r2_prod[2*W-1:W] != {W{r2_prod[W-1]}});
    wire [W-1:0] res2 = r2_mul_lo ? r2_prod[W-1:0]
                      : r2_mul_hi ? r2_prod[2*W-1:W]
                      : r2_sat    ? r2_lim
                      :             r2_res;

    // ---------------------------------------------------------------- R3
    // The N, Z and V output bits are also the flag state: operations that do not
    // write a flag keep the value of the operation before them.
    reg [W-1:0]  r3_res;
    reg          f_n, f_z, f_c, f_v, r3_err, q_r;
    reg [TW-1:0] r3_tag;

    always @(posedge clk or negedge rst_n)
        if (!rst_n)       r3_v <= 1'b0;
        else if (r3_free) r3_v <= r2_v;

    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin
            r3_res <= ZERO; r3_err <= 1'b0; r3_tag <= {TW{1'b0}};
            f_n <= 1'b0; f_z <= 1'b0; f_c <= 1'b0; f_v <= 1'b0; acc <= ZERO;
        end else if (r2_go) begin
            r3_res <= res2;
            r3_err <= ~r2_legal;
            r3_tag <= r2_tag;
            f_c    <= r2_c;
            if (r2_legal) begin
                f_n <= res2[W-1];
                f_z <= (res2 == ZERO);
            end
            if (r2_mul_lo)    f_v <= mul_ovf;
            else if (r2_wr_v) f_v <= r2_vf;
            if (r2_wr_acc)    acc <= res2;
        end

    always @(posedge clk or negedge rst_n)
        if (!rst_n)              q_r <= 1'b0;
        else if (r2_go & r2_sat) q_r <= 1'b1;
        else if (q_clr)          q_r <= 1'b0;

    assign out_valid = r3_v;
    assign out_res   = r3_res;
    assign out_flags = {f_n, f_z, f_c, f_v};
    assign out_err   = r3_err;
    assign out_tag   = r3_tag;
    assign q         = q_r;
endmodule
