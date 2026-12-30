// Self-checking testbench for vending_machine: a customer, a motor, a coin hopper
// and an accountant. The accountant finds change by trying every combination of
// coins, so it does not share the "largest coin first" idea with the RTL.
`timescale 1ns/1ps
module tb_vending;
    parameter N_RANDOM = 60000;
    localparam N = 4, MAXC = 20, CAP = 31, VT = 8, IT = 30;
    reg clk = 0, rst_n = 1, tick = 0;
    always #5 clk = ~clk;
    reg coin_valid = 0, sel_valid = 0, cancel = 0, drop = 0, pay_ready = 0, svc_wr = 0;
    reg [1:0] coin_type = 0, sel_item = 0; reg [2:0] svc_addr = 0; reg [4:0] svc_data = 0;
    wire coin_keep, coin_return, pay_valid, exact_only, svc_ready;
    wire [N-1:0] motor; wire [1:0] pay_type, msg; wire [4:0] credit; wire [15:0] sales, box;

    vending_machine dut (.clk(clk), .rst_n(rst_n), .tick(tick),
        .coin_valid(coin_valid), .coin_type(coin_type), .coin_keep(coin_keep), .coin_return(coin_return),
        .sel_valid(sel_valid), .sel_item(sel_item), .cancel(cancel), .motor(motor), .drop(drop),
        .pay_valid(pay_valid), .pay_type(pay_type), .pay_ready(pay_ready), .credit_o(credit), .msg(msg),
        .exact_only(exact_only), .svc_wr(svc_wr), .svc_addr(svc_addr), .svc_data(svc_data),
        .svc_ready(svc_ready), .sales(sales), .box(box));

    integer errors = 0, checks = 0, seed = 7, i, j, k, a, b, c, d;
    task check(input ok, input [56*8-1:0] what);
        begin
            checks = checks + 1;
            if (!ok) begin
                errors = errors + 1;
                if (errors < 10) $display("ERROR t=%0t: %0s (credit %0d, 5:%0d 10:%0d 20:%0d)", $time, what, credit, t[0], t[1], t[2]);
                if ($test$plusargs("stop")) $finish(0);    // used by make bugs
            end
        end
    endtask

    // ---- accountant --------------------------------------------------------
    integer t [0:2];                // coins in the tubes
    integer stock [0:3], price [0:3];
    reg     bad [0:3];              // jammed motor
    integer m_credit, m_sales, m_box, m_total, idle;
    integer best;                   // fewest coins for an amount, -1 if impossible
    task fewest(input integer amount, input integer n5, n10, n20);
        integer x, y, z;
        begin
            best = -1;
            for (z = 0; z <= n20 && 4*z <= amount; z = z + 1)
                for (y = 0; y <= n10 && 4*z + 2*y <= amount; y = y + 1) begin
                    x = amount - 4*z - 2*y;
                    if (x <= n5 && (best < 0 || x + y + z < best)) best = x + y + z;
                end
        end
    endtask

    integer n_sold = 0, n_so = 0, n_money = 0, n_nochg = 0, n_jam = 0, n_ret = 0, n_box = 0, n_time = 0, n_cancel = 0, n_same = 0, n_paid = 0;

    task clock; begin @(posedge clk); #1;
        check(m_total == 1*dut.tube5 + 2*dut.tube10 + 4*dut.tube20 + box, "money in the machine does not add up");
        check(dut.tube5 == t[0] && dut.tube10 == t[1] && dut.tube20 == t[2], "coin tubes");
        check(credit == m_credit, "credit on the display");
        check(sales == m_sales && box == m_box, "sales or cash box");
        check((motor & (motor - 1)) == 0 && !(motor != 0 && pay_valid), "motors");
        fewest(1, t[0], t[1], t[2]); a = best; fewest(2, t[0], t[1], t[2]); b = best; fewest(3, t[0], t[1], t[2]);
        check(exact_only == (a < 0 || b < 0 || best < 0), "exact-money lamp");
        tick = ($random(seed) & 1);
    end endtask

    // One idle clock with optional coin. The answer comes after the edge.
    task coin(input [1:0] ty, input accepting);
        integer v; reg ok;
        begin
            v = 1 << ty;
            ok = accepting && ty != 3 && m_credit + v <= MAXC;
            coin_valid = 1; coin_type = ty;
            if (ok) begin
                m_credit = m_credit + v; m_total = m_total + v;
                if (t[ty] == CAP) begin m_box = m_box + v; n_box = n_box + 1; end else t[ty] = t[ty] + 1;
            end else n_ret = n_ret + 1;
            clock; coin_valid = 0;
            check(coin_keep === ok && coin_return === !ok, "coin answer");
            fewest(m_credit, t[0], t[1], t[2]);
            check(best >= 0, "credit could not be paid back");
        end
    endtask

    task nothing; begin clock; check(!coin_keep && !coin_return, "coin answer without a coin"); end endtask

    // The machine must now pay out all the credit with the fewest coins
    task payout;
        integer n, guard;
        begin
            fewest(m_credit, t[0], t[1], t[2]); n = best; guard = 0;
            check(n >= 0, "refund impossible");
            while (m_credit > 0 && guard < 400) begin
                guard = guard + 1;
                check(pay_valid === 1'b1, "change is missing");
                pay_ready = ($random(seed) & 3) == 0;
                // buttons and coins during the payout must have no effect
                if (($random(seed) & 7) == 0) begin sel_valid = 1; cancel = $random(seed); sel_item = $random(seed); end
                if (pay_ready) begin
                    check(t[pay_type] > 0 && (1 << pay_type) <= m_credit, "coin paid that is not there");
                    t[pay_type] = t[pay_type] - 1; n = n - 1; n_paid = n_paid + 1;
                    m_credit = m_credit - (1 << pay_type); m_total = m_total - (1 << pay_type);
                end
                if (($random(seed) & 7) == 0) coin($random(seed), 0); else nothing;
                pay_ready = 0; sel_valid = 0; cancel = 0;
            end
            check(n == 0, "not the smallest number of coins");
            check(pay_valid === 1'b0, "change after the end");
            nothing;                                // one clock: PAY sees credit 0
            check(svc_ready === 1'b1, "not ready for the next customer");
        end
    endtask

    // Press a button; `mode`: 0 item falls, 1 motor jams. A coin may arrive in the same clock.
    task press(input [1:0] it, input integer mode, input with_coin, input [1:0] ty);
        integer n; reg [1:0] want;
        begin
            sel_valid = 1; sel_item = it;
            if (with_coin) begin coin(ty, 1); n_same = n_same + 1; end else nothing;
            sel_valid = 0;
            fewest(m_credit - price[it], t[0], t[1], t[2]);
            want = (stock[it] == 0 || bad[it]) ? 1 : m_credit < price[it] ? 2 : best < 0 ? 3 : 0;
            if (($random(seed) & 7) == 0) coin($random(seed), 0); else nothing;     // CHECK
            check(msg === want, "message after a button");
            if (want != 0) begin
                check(motor === 0, "motor runs without a sale"); idle = 0;
                if (want == 1) n_so = n_so + 1; if (want == 2) n_money = n_money + 1; if (want == 3) n_nochg = n_nochg + 1;
            end else begin
                check(motor === (1 << it), "wrong motor");
                n = $random(seed) & 7; j = 0;
                if (mode == 0) begin
                    // drop after n ticks at the most, always inside the time limit
                    while (j < n) begin if (tick) j = j + 1; if (($random(seed) & 15) == 0) coin($random(seed), 0); else nothing; check(motor === (1 << it), "motor stopped early"); end
                    drop = 1;
                    m_credit = m_credit - price[it]; m_sales = m_sales + price[it]; stock[it] = stock[it] - 1;
                    nothing; drop = 0; n_sold = n_sold + 1;
                end else begin
                    while (j < VT) begin if (tick) j = j + 1; nothing; check(motor === (1 << it), "motor stopped early"); end
                    nothing; bad[it] = 1; n_jam = n_jam + 1;
                end
                check(motor === 0, "motor must stop");
                payout;
            end
        end
    endtask

    task do_cancel; begin
        cancel = 1; sel_valid = $random(seed); sel_item = $random(seed);
        if (($random(seed) & 3) == 0) coin($random(seed), 1); else nothing;
        cancel = 0; sel_valid = 0; n_cancel = n_cancel + 1;
        check(motor === 0, "cancel must win over a button");
        payout;
    end endtask

    task service(input [2:0] ad, input [4:0] v);
        begin
            svc_wr = 1; svc_addr = ad; svc_data = v;
            if (m_credit == 0) case (ad)
                4, 5, 6: begin m_total = m_total + (v - t[ad-4]) * (1 << (ad-4)); t[ad-4] = v; end
                0, 1, 2, 3: begin stock[ad] = v; bad[ad] = 0; end
                default: ;
            endcase
            nothing; svc_wr = 0;
        end
    endtask

    task timeout;       // the customer walks away: the money must come back by itself
        begin
            j = 0;      // the last coin or message was in the clock before
            while (!pay_valid && j < 40) begin if (tick) j = j + 1; nothing; end
            check(j == IT || j == IT + 1, "idle time before the refund");
            n_time = n_time + 1; payout;
        end
    endtask

    task reset; begin
        rst_n = 1; #1; rst_n = 0; #2;
        for (k = 0; k < 4; k = k + 1) begin stock[k] = 0; bad[k] = 0; end
        t[0] = 0; t[1] = 0; t[2] = 0; m_credit = 0; m_sales = 0; m_box = 0; m_total = 0;
        check(credit === 0 && motor === 0 && !pay_valid && svc_ready, "reset values");
        @(posedge clk); #1; rst_n = 1;
    end endtask

    initial begin
        price[0] = 2; price[1] = 4; price[2] = 7; price[3] = 13;
        if ($test$plusargs("vcd")) begin $dumpfile("sim/vending.vcd"); $dumpvars(0, tb_vending); end
        // 1. "Can this amount be paid?" for every amount and every filling of the tubes
        for (a = 0; a <= MAXC; a = a + 1) for (b = 0; b <= CAP; b = b + 1) for (c = 0; c <= CAP; c = c + 1) for (d = 0; d <= CAP; d = d + 1) begin
            // beyond 20 coins of a kind nothing changes for amounts up to 20 units
            if (b <= 21 && c <= 11 && d <= 6 || (b ^ c ^ d ^ a) % 5 == 0) begin
                fewest(a, b, c, d);
                checks = checks + 1;
                if (dut.payable(a[4:0], b[4:0], c[4:0], d[4:0]) !== (best >= 0)) begin
                    errors = errors + 1; if (errors < 10) $display("ERROR payable(%0d) with %0d %0d %0d", a, b, c, d); end
            end
        end
        // 2. Directed cases
        reset;
        press(0, 0, 0, 0);                              // empty machine: sold out
        for (i = 0; i < 4; i = i + 1) service(i, 3);
        press(0, 0, 0, 0);                              // no money
        coin(0, 1); press(0, 0, 0, 0); press(0, 0, 1, 0); // 5 is too little; the second 5 comes with the button
        coin(2, 1); press(0, 0, 0, 0);                  // 20 for a 10 rupee item: change is there from before
        reset; for (i = 0; i < 4; i = i + 1) service(i, 2);
        coin(2, 1); press(0, 0, 0, 0);                  // only one 20 inside: no change
        check(credit == 4, "money must stay after 'no change'");
        press(1, 0, 0, 0);                              // exact money works
        coin(2, 1); coin(2, 1); coin(2, 1); coin(2, 1); coin(2, 1); coin(0, 1); // 100 rupees, then one too many
        press(3, 1, 0, 0);                              // no change for 35
        do_cancel;
        service(4, 31); service(5, 0); service(6, 0);
        coin(2, 1); coin(2, 1); coin(2, 1); coin(2, 1); press(3, 1, 0, 0);  // jam: full refund
        coin(2, 1); press(3, 0, 0, 0); do_cancel;       // jammed item counts as sold out
        service(3, 5); coin(2, 1); coin(2, 1); coin(2, 1); coin(2, 1); press(3, 0, 0, 0);
        coin(3, 1);                                     // unknown metal
        coin(1, 1); service(1, 9); press(2, 0, 0, 0); timeout;           // service door has no effect with a customer
        // 3. Random customers
        for (i = 0; i < N_RANDOM; i = i + 1) begin
            if (i % 3000 == 2999 && m_credit == 0) begin reset; i = i + 1; end
            if (m_credit == 0 && ($random(seed) & 1)) begin     // the owner refills, and sometimes empties or fills the tubes
                for (c = 0; c < 4; c = c + 1) if (stock[c] == 0 || bad[c]) service(c, $random(seed) & 7);
                if (($random(seed) & 1) == 0) begin d = $random(seed) & 1; for (c = 4; c < 7; c = c + 1) service(c, d ? $random(seed) & 3 : 28 + ($random(seed) & 3)); end
            end
            case ($random(seed) & 15)
                0, 1, 2, 3, 4, 5, 6: coin((($random(seed) & 31) == 0) ? 3 : (i & 192) == 0 ? 2 : ($random(seed) & 3) % 3, 1);
                7: nothing;
                8, 9, 10, 11, 12: press($random(seed), ($random(seed) & 63) == 0, ($random(seed) & 7) == 0, $random(seed));
                13: if (($random(seed) & 3) == 0) do_cancel;
                14: if (m_credit != 0 && ($random(seed) & 7) == 0) begin coin(3, 1); press(0, 0, 0, 0); if (m_credit != 0) timeout; end
                15: if (($random(seed) & 3) == 0 || m_credit != 0) service($random(seed), ($random(seed) & 1) ? $random(seed) : $random(seed) & 3);
            endcase
        end
        $display("  sold %0d, sold out %0d, more money %0d, no change %0d, jams %0d, cancels %0d, walked away %0d",
                 n_sold, n_so, n_money, n_nochg, n_jam, n_cancel, n_time);
        $display("  coins returned at once %0d, paid as change %0d, to the cash box %0d; button and coin in one clock %0d", n_ret, n_paid, n_box, n_same);
        check(n_sold > 1000 && n_nochg > 100 && n_jam > 50 && n_box > 50 && n_time > 50 && n_same > 500, "random test too weak");
        if (errors == 0) $display("PASSED vending: %0d checks, 0 errors", checks);
        else             $display("FAILED vending: %0d errors in %0d checks", errors, checks);
        $finish;
    end
endmodule
