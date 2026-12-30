`timescale 1ns/1ps
// =============================================================================
// Finds the source with the highest priority. Equal priorities: the lowest ID wins.
//
// A binary tree of comparators: 2^L leaves, L levels. Leaf 0 is "no interrupt" with
// priority 0. A right-hand input wins only if it is GREATER, so all ties go left, to the
// lower ID. That also makes the answer ID 0 when no source has a priority above 0.
//
// PIPE = 0  no registers        PIPE = 1  register at the root
// PIPE = 2  registers at the root and in the middle of the tree
// =============================================================================
module plic_select #(parameter NSRC = 31, PW = 3, IDW = 5, PIPE = 1) (
    input  wire                   clk, rst_n,
    input  wire [NSRC:0]          active,         // pending and enabled, bit 0 unused
    input  wire [PW*(NSRC+1)-1:0] prio,
    output wire [IDW-1:0]         best_id,
    output wire [PW-1:0]          best_prio
);
    localparam L   = IDW;
    localparam MID = (L / 2 > 0) ? L / 2 : 1;
    genvar d, k;
    generate
        for (d = L; d >= 0; d = d - 1) begin : lv         // level d has 2^d nodes
            wire [(PW<<d)-1:0]  cp, p;                    // before and after the optional register
            wire [(IDW<<d)-1:0] ci, id;
            for (k = 0; k < (1 << d); k = k + 1) begin : n
                if (d == L) begin : g_leaf
                    assign ci[IDW*k +: IDW] = k[IDW-1:0];
                    if (k >= 1 && k <= NSRC) begin : g_src
                        assign cp[PW*k +: PW] = active[k] ? prio[PW*k +: PW] : {PW{1'b0}};
                    end else begin : g_none
                        assign cp[PW*k +: PW] = {PW{1'b0}};
                    end
                end else begin : g_cmp
                    wire [PW-1:0] pl = lv[d+1].p[PW*(2*k)   +: PW];
                    wire [PW-1:0] pr = lv[d+1].p[PW*(2*k+1) +: PW];
                    wire right = pr > pl;
                    assign cp[PW*k +: PW]   = right ? pr : pl;
                    assign ci[IDW*k +: IDW] = right ? lv[d+1].id[IDW*(2*k+1) +: IDW] : lv[d+1].id[IDW*(2*k) +: IDW];
                end
            end
            if ((d == 0 && PIPE >= 1) || (d == MID && PIPE >= 2)) begin : g_reg
                reg [(PW<<d)-1:0]  p_q;
                reg [(IDW<<d)-1:0] id_q;
                always @(posedge clk or negedge rst_n)
                    if (!rst_n) begin p_q <= 0;  id_q <= 0;  end
                    else        begin p_q <= cp; id_q <= ci; end
                assign p  = p_q;
                assign id = id_q;
            end else begin : g_wire
                assign p  = cp;
                assign id = ci;
            end
        end
    endgenerate
    assign best_id   = lv[0].id;
    assign best_prio = lv[0].p;
endmodule
