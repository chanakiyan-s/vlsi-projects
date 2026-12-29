`timescale 1ns/1ps
`include "bp_types.vh"
// Branch target buffer: a small set-associative cache, looked up with the fetch
// address. It answers "is there a branch here, of what kind, and where does it go"
// before the instruction itself has been read.
//   * Only TAKEN branches are stored. A miss means "carry on with PC + 4", so a
//     branch that is never taken needs no entry.
//   * Victim: an empty way first, otherwise a rotating pointer per set.
module bp_btb #(
    parameter AW     = 30,              // word address width
    parameter SET_AW = 4,               // 2**SET_AW sets
    parameter WAYS   = 2,
    parameter TAG_W  = 26               // up to AW - SET_AW. Fewer bits: smaller, false hits
) (
    input  wire          clk,
    input  wire          rst_n,
    // lookup, combinational
    input  wire [AW-1:0] p_pc,
    output reg           p_hit,
    output reg  [2:0]    p_type,
    output reg  [AW-1:0] p_target,
    // resolved instruction
    input  wire          u_valid,
    input  wire          u_mispredict,
    input  wire [AW-1:0] u_pc,
    input  wire [2:0]    u_type,
    input  wire          u_taken,
    input  wire [AW-1:0] u_target
);
    localparam SETS = 1 << SET_AW;
    localparam WW   = (WAYS > 1) ? $clog2(WAYS) : 1;
    localparam EW   = TAG_W + 3 + AW;                 // {tag, type, target}
    localparam [31:0] LAST_WAY = WAYS - 1;

    reg [WAYS-1:0] vld [0:SETS-1];
    reg [WW-1:0]   ptr [0:SETS-1];

    wire [SET_AW-1:0] p_set = p_pc[SET_AW-1:0];
    wire [SET_AW-1:0] u_set = u_pc[SET_AW-1:0];
    wire [TAG_W-1:0]  p_tag = p_pc[SET_AW +: TAG_W];
    wire [TAG_W-1:0]  u_tag = u_pc[SET_AW +: TAG_W];

    generate if (SET_AW + TAG_W < AW) begin : g_partial
        wire unused = &{1'b0, p_pc[AW-1:SET_AW+TAG_W], u_pc[AW-1:SET_AW+TAG_W]};
    end endgenerate

    // one storage array per way
    wire [WAYS*EW-1:0] p_ent, u_ent;
    wire [WAYS-1:0]    we;
    genvar w;
    generate for (w = 0; w < WAYS; w = w + 1) begin : g_way
        reg [EW-1:0] mem [0:SETS-1];
        assign p_ent[w*EW +: EW] = mem[p_set];
        assign u_ent[w*EW +: EW] = mem[u_set];
        always @(posedge clk) if (we[w]) mem[u_set] <= {u_tag, u_type, u_target};
    end endgenerate

    integer i, j;
    always @(*) begin
        p_hit = 1'b0; p_type = `BP_NONE; p_target = {AW{1'b0}};
        for (i = 0; i < WAYS; i = i + 1)
            if (vld[p_set][i] && p_ent[i*EW + AW + 3 +: TAG_W] == p_tag) begin
                p_hit    = 1'b1;
                p_type   = p_ent[i*EW + AW +: 3];
                p_target = p_ent[i*EW +: AW];
            end
    end

    // where is, or where goes, the entry of the resolved instruction
    reg          u_hit, has_free;
    reg [2:0]    u_old_type;
    reg [WW-1:0] hit_way, free_way;
    always @(*) begin
        u_hit = 1'b0; u_old_type = `BP_NONE; hit_way = {WW{1'b0}};
        has_free = 1'b0; free_way = {WW{1'b0}};
        for (j = WAYS - 1; j >= 0; j = j - 1) begin
            if (vld[u_set][j] && u_ent[j*EW + AW + 3 +: TAG_W] == u_tag) begin
                u_hit      = 1'b1;
                hit_way    = j[WW-1:0];
                u_old_type = u_ent[j*EW + AW +: 3];
            end
            if (!vld[u_set][j]) begin has_free = 1'b1; free_way = j[WW-1:0]; end
        end
    end

    wire          store  = u_valid && u_taken;
    wire          evict  = store && !u_hit && !has_free;
    wire [WW-1:0] wr_way = u_hit ? hit_way : has_free ? free_way : ptr[u_set];
    // An entry that made an instruction jump although it is not that kind of
    // branch is stale (code was changed) or a false hit of a short tag: drop it.
    wire          drop   = u_valid && u_mispredict && !u_taken && u_hit &&
                           !(u_type == `BP_COND && u_old_type == `BP_COND);

    generate for (w = 0; w < WAYS; w = w + 1) begin : g_we
        assign we[w] = store && (wr_way == w);
    end endgenerate

    integer s;
    always @(posedge clk or negedge rst_n)
        if (!rst_n)
            for (s = 0; s < SETS; s = s + 1) begin
                vld[s] <= {WAYS{1'b0}};
                ptr[s] <= {WW{1'b0}};
            end
        else begin
            if (store) vld[u_set][wr_way]  <= 1'b1;
            if (drop)  vld[u_set][hit_way] <= 1'b0;
            if (evict) ptr[u_set] <= (ptr[u_set] == LAST_WAY[WW-1:0]) ? {WW{1'b0}} : ptr[u_set] + 1'b1;
        end
endmodule
