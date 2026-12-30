// Helper invariants ("lemmas") for the k-induction proof of sync_fifo.
// This file is included INSIDE the FIFO, so it can see the pointers and memory.
// The lemmas connect the state of the checker to the state of the design.
`include "prop.vh"
wire [LW-1:0] m_level, t_ahead;
wire          t_on;
wire [DW-1:0] t_data;
(* anyseq *) wire track;
fifo_checker #(.DW(DW), .DEPTH(DEPTH)) chk (.*);

wire [LW:0] wsum = rptr + count;
wire [LW:0] tsum = rptr + t_ahead;
always @(posedge clk) if (rst_n) begin
    `PROP(L1_range, count <= DEPTH && wptr < DEPTH && rptr < DEPTH)
    `PROP(L2_ptrs, wptr == (wsum >= DEPTH ? wsum - DEPTH : wsum))   // distance = count
    `PROP(L3_level, m_level == count)
    `PROP(L4_ahead, !t_on || t_ahead < count)
    `PROP(L5_place, !t_on || mem[tsum >= DEPTH ? tsum - DEPTH : tsum] == t_data)
end
