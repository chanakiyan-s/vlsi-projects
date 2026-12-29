// Dadda tree: works on columns of bits, not on rows. Each stage has a target height
// (..., 13, 9, 6, 4, 3, 2) and uses only as many adders as it needs to reach it.
// MASK marks the row bits that can be 1. All others are ignored.
//
// A constant function plans the whole tree first. For every stage and column it
// stores three bytes: {half adders, full adders, bits that enter}.
module tree_dadda #(
    parameter               NR   = 9,
    parameter               PW   = 32,
    parameter [NR*PW-1:0]   MASK = {(NR*PW){1'b1}}
) (
    input  wire [NR*PW-1:0] rows,
    output wire [PW-1:0]    s, c
);
    function integer target;            // 2, 3, 4, 6, 9, 13, 19, 28, 42, 63, ...
        input integer j;
        integer k;
        begin
            target = 2;
            for (k = 0; k < j; k = k + 1) target = (3*target) / 2;
        end
    endfunction

    // Entry (r, k) counts the used bits of column k above row r. That is the place of
    // bit (r, k) in its packed column. Entry (NR, k) is the height of the column.
    function [(NR+1)*PW*8-1:0] make_pack;
        input integer unused;
        integer r, k, n;
        begin
            for (k = 0; k < PW; k = k + 1) begin
                n = 0;
                for (r = 0; r <= NR; r = r + 1) begin
                    make_pack[(r*PW + k)*8 +: 8] = n[7:0];
                    if (r < NR) if (MASK[r*PW + k]) n = n + 1;
                end
            end
        end
    endfunction

    localparam [(NR+1)*PW*8-1:0] PACK = make_pack(0);

    function integer tallest;
        input integer unused;
        integer k;
        begin
            tallest = 0;
            for (k = 0; k < PW; k = k + 1)
                if ({24'd0, PACK[(NR*PW + k)*8 +: 8]} > tallest) tallest = {24'd0, PACK[(NR*PW + k)*8 +: 8]};
        end
    endfunction

    function integer stages;
        input integer h;
        begin
            stages = 0;
            while (target(stages) < h) stages = stages + 1;
        end
    endfunction

    localparam MH = tallest(0);         // height of the tallest column
    localparam ST = stages(MH);

    function [(ST+1)*PW*24-1:0] make_plan;
        input integer unused;
        integer st, k, h, cin, extra, fa, ha;
        begin
            make_plan = 0;
            for (k = 0; k < PW; k = k + 1) make_plan[k*24 +: 8] = PACK[(NR*PW + k)*8 +: 8];
            for (st = 0; st < ST; st = st + 1) begin
                cin = 0;                // carries that arrive from the column to the right
                for (k = 0; k < PW; k = k + 1) begin
                    h     = {24'd0, make_plan[(st*PW + k)*24 +: 8]};
                    extra = h + cin - target(ST - 1 - st);
                    fa    = (extra > 0) ? extra / 2 : 0;
                    ha    = (extra > 0) ? extra % 2 : 0;
                    make_plan[(st*PW + k)*24 + 8  +: 8] = fa[7:0];
                    make_plan[(st*PW + k)*24 + 16 +: 8] = ha[7:0];
                    h     = h + cin - 2*fa - ha;
                    make_plan[((st+1)*PW + k)*24  +: 8] = h[7:0];
                    cin = fa + ha;
                end
            end
        end
    endfunction

    localparam [(ST+1)*PW*24-1:0] PLAN = make_plan(0);

    genvar st, k, r;
    generate
        // One small bus per stage and column. (One wide bus for a whole stage works too,
        // but every bit that changes then wakes up the whole stage, over 50 times slower to simulate.)
        for (st = 0; st <= ST; st = st + 1) begin : g_st
            for (k = 0; k < PW; k = k + 1) begin : g_k
                wire [MH-1:0] bits;     // the bits that enter this stage
                wire [MH-1:0] carry;    // the carries made here, for column k+1
            end
        end

        for (k = 0; k < PW; k = k + 1) begin : g_pack
            localparam integer H = {24'd0, PACK[(NR*PW + k)*8 +: 8]};
            for (r = 0; r < NR; r = r + 1) begin : g_row
                localparam integer N = {24'd0, PACK[(r*PW + k)*8 +: 8]};
                if (MASK[r*PW + k]) begin : g_used
                    assign g_st[0].g_k[k].bits[N] = rows[r*PW + k];
                end
            end
            if (H < MH) begin : g_zero
                assign g_st[0].g_k[k].bits[MH-1:H] = 0;
            end
        end

        for (st = 0; st < ST; st = st + 1) begin : g_red
            for (k = 0; k < PW; k = k + 1) begin : g_col
                localparam integer H  = {24'd0, PLAN[(st*PW + k)*24      +: 8]};
                localparam integer FA = {24'd0, PLAN[(st*PW + k)*24 + 8  +: 8]};
                localparam integer HA = {24'd0, PLAN[(st*PW + k)*24 + 16 +: 8]};
                localparam integer HO = {24'd0, PLAN[((st+1)*PW + k)*24  +: 8]};
                localparam integer CI = HO - (H - 2*FA - HA);       // carries from column k-1
                wire [MH-1:0] in = g_st[st].g_k[k].bits;
                wire [MH-1:0] sum, cy;
                for (r = 0; r < FA; r = r + 1) begin : g_fa
                    full_adder u_fa (.x(in[3*r]), .y(in[3*r+1]), .z(in[3*r+2]), .s(sum[r]), .c(cy[r]));
                end
                if (HA == 1) begin : g_ha
                    half_adder u_ha (.x(in[3*FA]), .y(in[3*FA+1]), .s(sum[FA]), .c(cy[FA]));
                end
                // bits that no adder touched
                if (H > 3*FA + 2*HA) begin : g_pass
                    assign sum[FA+HA +: H-3*FA-2*HA] = in[3*FA+2*HA +: H-3*FA-2*HA];
                end
                if (CI > 0) begin : g_cin
                    assign sum[HO-CI +: CI] = g_st[st].g_k[k-1].carry[CI-1:0];
                end
                if (HO < MH) begin : g_zero assign sum[MH-1:HO] = 0; end
                assign cy[MH-1:FA+HA] = 0;
                assign g_st[st].g_k[k].carry = cy;
                assign g_st[st+1].g_k[k].bits = sum;
            end
        end

        for (k = 0; k < PW; k = k + 1) begin : g_out
            assign s[k] = g_st[ST].g_k[k].bits[0];
            assign c[k] = g_st[ST].g_k[k].bits[1];
            assign g_st[ST].g_k[k].carry = 0;
        end
    endgenerate
endmodule
