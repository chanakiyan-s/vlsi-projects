// Round-robin arbiter, "rotate - pick - rotate back" architecture.
// Same ports and same behaviour as rr_arbiter (formal/ proves it). It stores a
// binary pointer instead of an N-bit mask: fewer flip-flops, more logic depth.
module rr_arbiter_rotate #(
    parameter N     = 4,
    parameter LOCK  = 1,
    parameter IDX_W = (N > 1) ? $clog2(N) : 1
) (
    input  wire             clk,
    input  wire             rst_n,
    input  wire [N-1:0]     req,
    input  wire             accept,
    output wire [N-1:0]     gnt,
    output wire [IDX_W-1:0] gnt_idx,
    output wire             gnt_valid
);
    localparam [IDX_W-1:0] INC = 1;

    reg  [IDX_W-1:0] ptr;               // requester with the best priority

    // 1. Rotate right by ptr. Two copies side by side make this correct for
    //    any N, not only powers of two.
    wire [N-1:0] rot_req, rot_pick, back_hi, back_lo;
    /* verilator lint_off UNUSEDSIGNAL */
    wire [N-1:0] unused_hi;
    /* verilator lint_on UNUSEDSIGNAL */
    assign {unused_hi, rot_req} = {req, req} >> ptr;
    // 2. Fixed priority on the rotated vector.
    prio_lsb #(.N(N)) u_pick (.req(rot_req), .pick(rot_pick));
    // 3. Rotate left by ptr; bits pushed out at the top come back at the bottom.
    assign {back_hi, back_lo} = {{N{1'b0}}, rot_pick} << ptr;
    wire [N-1:0] arb = back_hi | back_lo;

    reg  [N-1:0] held;
    wire         keep = (LOCK != 0) && (|(req & held));

    assign gnt       = keep ? held : arb;
    assign gnt_valid = |req;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            ptr  <= {IDX_W{1'b0}};
            held <= {N{1'b0}};
        end else begin
            held <= accept ? {N{1'b0}} : gnt;
            if (gnt_valid && accept)
                // No "wrap to 0 after N-1" is needed. If N is a power of two the
                // adder wraps by itself. If not, ptr = N shifts by one whole
                // copy, which is the same as ptr = 0.
                ptr <= gnt_idx + INC;
        end
    end

    onehot_to_bin #(.N(N), .IDX_W(IDX_W)) u_idx (.onehot(gnt), .idx(gnt_idx));
endmodule
