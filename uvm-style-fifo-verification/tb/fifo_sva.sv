// Protocol rules as SystemVerilog Assertions, bound to the DUT from outside.
// They see only the ports, never the data model.
module fifo_sva #(parameter DEPTH = 16, AF_LEVEL = 14, AE_LEVEL = 2, FWFT = 0, CW = 5) (
    input logic clk, rst_n, flush, wr_en, rd_en,
    input logic rvalid, full, empty, almost_full, almost_empty, overflow, underflow,
    input logic [CW-1:0] count
);
    import mini_uvm_pkg::*;
    function automatic void bad(string rule);
        mu_report::error("SVA", $sformatf("%m"), rule);
    endfunction

    wire do_wr = wr_en && !full  && !flush;
    wire do_rd = rd_en && !empty && !flush;
    wire [31:0] cnt = 32'(count);

`define RULE(NAME, EXPR) \
    NAME: assert property (@(posedge clk) disable iff (!rst_n) EXPR) else bad(`"NAME`");

    `RULE(a_count_range,   cnt <= DEPTH)
    `RULE(a_full,          full  == (cnt == DEPTH))
    `RULE(a_empty,         empty == (cnt == 0))
    `RULE(a_almost_full,   almost_full  == (cnt >= AF_LEVEL))
    `RULE(a_almost_empty,  almost_empty == (cnt <= AE_LEVEL))
    `RULE(a_count_up,      (do_wr && !do_rd) |=> cnt == $past(cnt) + 1)
    `RULE(a_count_down,    (do_rd && !do_wr) |=> cnt == $past(cnt) - 1)
    `RULE(a_count_hold,    (do_wr == do_rd && !flush) |=> cnt == $past(cnt))
    `RULE(a_flush_empties, flush |=> cnt == 0)
    `RULE(a_overflow,      (wr_en && full && !flush) |=> overflow)
    `RULE(a_no_overflow,   !(wr_en && full && !flush) |=> !overflow)
    `RULE(a_underflow,     (rd_en && empty && !flush) |=> underflow)
    `RULE(a_no_underflow,  !(rd_en && empty && !flush) |=> !underflow)

    generate
        if (FWFT != 0) begin : g_fwft
            `RULE(a_rvalid_fwft, rvalid == !empty)
        end else begin : g_std
            `RULE(a_rvalid,      do_rd |=> rvalid)
            `RULE(a_no_rvalid,   !do_rd |=> !rvalid)
        end
    endgenerate
`undef RULE
endmodule

bind sync_fifo fifo_sva #(
    .DEPTH(DEPTH), .AF_LEVEL(AF_LEVEL), .AE_LEVEL(AE_LEVEL), .FWFT(FWFT), .CW(CW)
) u_sva (.*);
