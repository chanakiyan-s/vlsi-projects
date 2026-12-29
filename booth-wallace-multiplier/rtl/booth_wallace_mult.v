// Integer multiplier with an optional addend: p = a * b + c, modulo 2^(2W).
//   BOOTH = 1  radix-4 Booth partial products (about W/2 rows)
//           0  plain AND partial products (W+1 rows)
//   TREE  = 0  linear chain, 1 Wallace tree, 2 Dadda tree
//   MAC   = 1  c is added inside the tree, as one more row. 0: c is ignored
//   PIPE  = 0  no registers. 1: output. 2: + after the tree. 3: + before the tree
// a_signed and b_signed choose signed or unsigned for each operand and each
// operation, so one core does MUL, MULH, MULHSU and MULHU of RISC-V.
// en = 0 freezes the whole pipeline.
module booth_wallace_mult #(
    parameter W     = 16,       // at least 4
    parameter BOOTH = 1,
    parameter TREE  = 1,
    parameter MAC   = 0,
    parameter PIPE  = 3
) (
    input  wire           clk,
    input  wire           rst_n,
    input  wire           en,
    input  wire           in_valid,
    input  wire [W-1:0]   a,
    input  wire [W-1:0]   b,
    input  wire           a_signed,
    input  wire           b_signed,
    input  wire [2*W-1:0] c,
    output wire           out_valid,
    output wire [2*W-1:0] p
);
    localparam PW  = 2*W;
    localparam NPP = (BOOTH != 0) ? W/2 + 1 + W % 2 : W + 1;    // partial product rows
    localparam NR  = NPP + ((MAC != 0) ? 1 : 0);

    // Bits that can be 1, for the Dadda tree. Must match pp_booth and pp_and
    function [NR*PW-1:0] make_mask;
        input integer unused;
        integer i, k, lo, hi;
        begin
            make_mask = 0;
            for (i = 0; i < NR; i = i + 1) begin
                if (i >= NPP)                       begin lo = 0;     hi = PW - 1;      end // addend
                else if (BOOTH == 0)                begin lo = i;     hi = i + W;       end
                else if (i == 0)                    begin lo = 0;     hi = W + 3;       end
                else if (i > W/2)                   begin lo = 2*i-2; hi = 2*i - 2;     end // last "+1"
                else                                begin lo = 2*i;   hi = 2*i + W + 2; end
                for (k = 0; k < PW; k = k + 1)
                    if (k >= lo && k <= hi) make_mask[i*PW + k] = 1'b1;
                if (BOOTH != 0 && i > 0 && i <= W/2) make_mask[i*PW + 2*i - 2] = 1'b1;      // "+1"
                if (BOOTH == 0 && i == 0)            make_mask[W + 1]          = 1'b1;
            end
        end
    endfunction
    localparam [NR*PW-1:0] MASK = make_mask(0);

    // One extra bit turns signed and unsigned operands into signed ones
    wire [W:0] ax = {a_signed & a[W-1], a};
    wire [W:0] bx = {b_signed & b[W-1], b};

    // 1. Partial products
    wire [NR*PW-1:0] rows;
    wire [NR*PW-1:0] rows_q;
    generate
        if (BOOTH != 0) begin : g_booth
            pp_booth #(.W(W)) u_pp (.a(ax), .b(bx), .rows(rows[0 +: NPP*PW]));
        end else begin : g_and
            pp_and #(.W(W)) u_pp (.a(ax), .b(bx), .rows(rows[0 +: NPP*PW]));
        end
        if (MAC != 0) begin : g_mac
            assign rows[NPP*PW +: PW] = c;
        end
    endgenerate

    // 2. Reduce all rows to two
    wire [PW-1:0] ts, tc, ts_q, tc_q;
    generate
        if (TREE == 0) begin : g_linear
            tree_linear #(.NR(NR), .PW(PW)) u_tree (.rows(rows_q), .s(ts), .c(tc));
        end else if (TREE == 1) begin : g_wallace
            tree_wallace #(.NR(NR), .PW(PW)) u_tree (.rows(rows_q), .s(ts), .c(tc));
        end else begin : g_dadda
            tree_dadda #(.NR(NR), .PW(PW), .MASK(MASK)) u_tree (.rows(rows_q), .s(ts), .c(tc));
        end
    endgenerate

    // 3. The only carry-propagate adder
    wire [PW-1:0] sum = ts_q + tc_q;

    // Pipeline. Data registers need no reset, only the valid bits do
    wire v1, v2;
    generate
        if (PIPE >= 3) begin : g_r1
            reg [NR*PW-1:0] q;
            reg             v;
            always @(posedge clk) if (en) q <= rows;
            always @(posedge clk or negedge rst_n)
                if (!rst_n) v <= 1'b0; else if (en) v <= in_valid;
            assign rows_q = q;
            assign v1     = v;
        end else begin : g_w1
            assign rows_q = rows;
            assign v1     = in_valid;
        end
        if (PIPE >= 2) begin : g_r2
            reg [PW-1:0] qs, qc;
            reg          v;
            always @(posedge clk) if (en) begin qs <= ts; qc <= tc; end
            always @(posedge clk or negedge rst_n)
                if (!rst_n) v <= 1'b0; else if (en) v <= v1;
            assign ts_q = qs;
            assign tc_q = qc;
            assign v2   = v;
        end else begin : g_w2
            assign ts_q = ts;
            assign tc_q = tc;
            assign v2   = v1;
        end
        if (PIPE >= 1) begin : g_r3
            reg [PW-1:0] q;
            reg          v;
            always @(posedge clk) if (en) q <= sum;
            always @(posedge clk or negedge rst_n)
                if (!rst_n) v <= 1'b0; else if (en) v <= v2;
            assign p         = q;
            assign out_valid = v;
        end else begin : g_w3
            assign p         = sum;
            assign out_valid = v2;
        end
    endgenerate
endmodule
