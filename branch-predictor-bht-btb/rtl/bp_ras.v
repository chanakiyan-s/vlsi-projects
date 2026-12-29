`timescale 1ns/1ps
`include "bp_types.vh"
// Return address stack: a circular buffer. Calls push, returns pop, both already
// at fetch time, so wrong-path instructions disturb it too. Each instruction
// therefore carries a snapshot {pointer, count, top entry}. A misprediction puts
// the snapshot back and then applies the operation of the resolved instruction.
module bp_ras #(
    parameter AW    = 30,
    parameter PTR_W = 3                 // 2**PTR_W entries
) (
    input  wire             clk,
    input  wire             rst_n,
    output wire [PTR_W-1:0] ptr_o,      // snapshot, taken before this fetch's own push or pop
    output wire [PTR_W:0]   cnt_o,
    output wire [AW-1:0]    top_o,
    // speculative operation of the instruction being fetched
    input  wire             f_valid,
    input  wire [2:0]       f_type,
    input  wire [AW-1:0]    f_link,     // return address to push
    // repair, has priority
    input  wire             r_valid,
    input  wire [PTR_W-1:0] r_ptr,
    input  wire [PTR_W:0]   r_cnt,
    input  wire [AW-1:0]    r_top,
    input  wire [2:0]       r_type,
    input  wire [AW-1:0]    r_link
);
    localparam DEPTH = 1 << PTR_W;
    localparam [PTR_W:0] FULL = DEPTH;

    reg [AW-1:0]    mem [0:DEPTH-1];
    reg [PTR_W-1:0] ptr;                // points at the top entry
    reg [PTR_W:0]   cnt;                // valid entries, stops at DEPTH

    assign ptr_o = ptr;
    assign cnt_o = cnt;
    assign top_o = mem[ptr];

    // start from the snapshot during a repair, otherwise from the current state
    wire [PTR_W-1:0] b_ptr  = r_valid ? r_ptr  : ptr;
    wire [PTR_W:0]   b_cnt  = r_valid ? r_cnt  : cnt;
    wire [2:0]       b_type = r_valid ? r_type : f_valid ? f_type : `BP_NONE;
    wire [AW-1:0]    b_link = r_valid ? r_link : f_link;

    wire empty   = (b_cnt == 0);
    wire replace = (b_type == `BP_RETCALL) && !empty;     // pop + push = overwrite the top
    wire push    = (b_type == `BP_CALL) || (b_type == `BP_RETCALL && empty);
    wire pop     = (b_type == `BP_RET) && !empty;
    wire [PTR_W-1:0] n_ptr = push ? b_ptr + 1'b1 : pop ? b_ptr - 1'b1 : b_ptr;

    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin
            ptr <= {PTR_W{1'b0}};
            cnt <= {(PTR_W+1){1'b0}};
        end else begin
            ptr <= n_ptr;
            cnt <= (push && b_cnt != FULL) ? b_cnt + 1'b1 : pop ? b_cnt - 1'b1 : b_cnt;
        end

    always @(posedge clk) begin
        if (r_valid)         mem[r_ptr] <= r_top;         // undo a wrong-path overwrite
        if (push || replace) mem[n_ptr] <= b_link;        // last assignment wins
    end
endmodule
