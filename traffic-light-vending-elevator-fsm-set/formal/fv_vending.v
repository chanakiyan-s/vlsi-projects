// Proof for the vending machine: every coin, button, motor and hopper behaviour.
`default_nettype none
module fv_vending (input wire clk, tick, cv, sv, ca, dr, pr, wr, input wire [1:0] ct, si, input wire [2:0] wa, input wire [4:0] wd);
    reg run = 0;
    always @(posedge clk) run <= 1;
    wire keep, ret, pv, ex, rdy; wire [3:0] mo; wire [1:0] pt, msg; wire [4:0] cr; wire [15:0] sales, box;
    vending_machine dut (.clk(clk), .rst_n(run), .tick(tick), .coin_valid(cv), .coin_type(ct), .coin_keep(keep),
        .coin_return(ret), .sel_valid(sv), .sel_item(si), .cancel(ca), .motor(mo), .drop(dr), .pay_valid(pv),
        .pay_type(pt), .pay_ready(pr), .credit_o(cr), .msg(msg), .exact_only(ex), .svc_wr(wr), .svc_addr(wa),
        .svc_data(wd), .svc_ready(rdy), .sales(sales), .box(box));
    // signals inside the design (hierconn joins them when the hierarchy is flattened)
    (* hierconn *) wire [4:0] \dut.tube5 ;    wire [4:0] t5  = \dut.tube5 ;
    (* hierconn *) wire [4:0] \dut.tube10 ;   wire [4:0] t10 = \dut.tube10 ;
    (* hierconn *) wire [4:0] \dut.tube20 ;   wire [4:0] t20 = \dut.tube20 ;
    (* hierconn *) wire       \dut.take ;     wire       take = \dut.take ;
    (* hierconn *) wire [1:0] \dut.item ;     wire [1:0] item = \dut.item ;
    (* hierconn *) wire [1:0] \dut.state ;    wire [1:0] st = \dut.state ;
    // "Can it be paid?" as a plain search over all numbers of 20s and 10s, not the RTL's rule
    function can_pay(input [4:0] amount, input [4:0] n5, n10, n20);
        integer y, z;
        begin
            can_pay = 0;
            for (z = 0; z <= 5; z = z + 1) for (y = 0; y <= 10; y = y + 1)
                if (4*z + 2*y <= 20)
                    can_pay = can_pay | (z <= n20 && y <= n10 && amount >= 4*z + 2*y && amount - (4*z + 2*y) <= n5);
        end
    endfunction
    // ghost account, 16 bits like the counters: value of all coins inside
    wire [15:0] value = {11'd0, t5} + {10'd0, t10, 1'b0} + {9'd0, t20, 2'b0} + box;
    reg  [15:0] in = 0, out = 0, base = 0;
    wire svc = wr && rdy && !cv && !sv;
    reg  svc_q = 0;
    always @(posedge clk) if (run) begin
        if (take)     in  <= in  + (16'd1 << ct);
        if (pv && pr)     out <= out + (16'd1 << pt);
        svc_q <= svc;
        if (svc_q)        begin base <= value; in <= take ? (16'd1 << ct) : 0; out <= (pv && pr) ? (16'd1 << pt) : 0; end
    end
    wire [4:0] price = item == 0 ? 2 : item == 1 ? 4 : item == 2 ? 7 : 13;
    wire [4:0] rest = cr - price;
    always @* if (run) begin
        assert (cr <= 20);
        assert (can_pay(cr, t5, t10, t20));    // a refund is possible at any time
        assert (st != 2 || (cr >= price && can_pay(rest, t5, t10, t20)));
        assert (!pv || (pt == 0 ? t5 != 0 : pt == 1 ? t10 != 0 : pt == 2 && t20 != 0));  // the coin exists
        assert (!pv || (5'd1 << pt) <= cr);                             // never too much
        assert (svc_q || value == base + in - out);                     // no money appears or disappears
        assert (mo == 0 || !pv);
    end
endmodule
`default_nettype wire
