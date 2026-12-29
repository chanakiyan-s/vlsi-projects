// Proof for ALL legal bursts: the step "next address" in rtl/axi_burst_next.v gives
// the closed formula of the AXI specification for every beat, and axi_burst_check
// accepts exactly the legal bursts.
module burst_proof #(parameter MEM_AW = 14, parameter SIZE_M = 3)(
    input [31:0] a, input [7:0] len, input [2:0] size, input [1:0] burst, input [7:0] n);
    wire [31:0] nb    = 32'd1 << size;
    wire [31:0] total = nb * (len + 32'd1);
    wire [31:0] al    = a & ~(nb - 32'd1);
    wire        pow   = len == 1 || len == 3 || len == 7 || len == 15;
    wire [31:0] low   = a & ~(total - 32'd1);           // only used by WRAP, total is a power of two there
    // the rules, written down one by one
    wire [32:0] byte_last = {1'b0, al} + total - 1;
    wire legal = (a < (32'd1 << MEM_AW)) && (size <= SIZE_M) &&
                 ((burst == 0 && len < 16) ||
                  (burst == 1 && byte_last[32:12] == a[31:12]) ||
                  (burst == 2 && pow && a == al));
    wire legal_ex = legal && burst != 0 && total <= 128 && len < 16 && (total & (total - 1)) == 0 && (a & (total - 1)) == 0;

    function [31:0] beat(input [31:0] k);                // address of beat k = 0, 1, 2...
        begin
            beat = (burst == 0 || k == 0) ? a : al + k * nb;
            if (burst == 2 && beat >= low + total) beat = beat - total;
        end
    endfunction
    wire [31:0] now = beat(n), want = beat(n + 32'd1);
    wire [11:0] got;
    wire bad, ex_ok; wire [6:0] mask;
    axi_burst_next u_next (.addr(now[11:0]), .len(len[3:0]), .size(size), .burst(burst), .next(got));
    axi_burst_check #(.ADDR_W(32), .MEM_AW(MEM_AW), .SIZE_M(SIZE_M)) u_chk (.addr(a), .len(len), .size(size), .burst(burst),
        .bad(bad), .ex_ok(ex_ok), .ex_mask(mask));
    always @* begin
        a_legal: assert (bad == !legal);
        a_excl:  assert (ex_ok == legal_ex);
        if (legal_ex) a_mask: assert (mask == total - 1);
        if (legal && n < len) begin
            a_next:  assert (got == want[11:0]);
            a_block: assert (want[31:12] == a[31:12]);   // the upper bits never change
        end
        c_wrap: cover (legal && burst == 2 && n < len && want < now);
    end
endmodule
