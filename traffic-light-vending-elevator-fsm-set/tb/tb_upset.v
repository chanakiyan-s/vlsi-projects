// Upset experiment on gate netlists: one bit of the state register is flipped
// (for example by a radiation particle) and the machine is watched afterwards.
// This is a measurement of what happens; only hard promises are checked.
`timescale 1ns/1ps
module tb_upset;
    reg clk = 0, rst_n = 1, tick = 0;
    always #5 clk = ~clk;
    integer errors = 0;

    // ---- traffic light: binary and one-hot ----------------------------------------
    reg night = 0, req = 0;
    wire [2:0] mb, sb, mh, sh; wire wb, wh, fb, fh;
    tl_bin b (.clk(clk), .rst_n(rst_n), .tick(tick), .car_main(req), .car_side(req), .ped_btn(req), .emg_main(1'b0),
              .emg_side(1'b0), .night(night), .main_o(mb), .side_o(sb), .walk_o(wb), .dont_o(), .ped_wait_o(), .fault_o(fb), .cause_o());
    tl_hot h (.clk(clk), .rst_n(rst_n), .tick(tick), .car_main(req), .car_side(req), .ped_btn(req), .emg_main(1'b0),
              .emg_side(1'b0), .night(night), .main_o(mh), .side_o(sh), .walk_o(wh), .dont_o(), .ped_wait_o(), .fault_o(fh), .cause_o());
    function bad(input [2:0] m, input [2:0] s, input w);    // people or cars in each other's way
        bad = ((m[1] || m[0]) && (s[1] || s[0])) || (w && (m[1:0] != 0 || s[1:0] != 0));
    endfunction
    integer t, k, n, i, clash, r_mon, r_ok, r_stuck, r_clash, max_clash;
    reg [2:0] seen, m, s; reg w, f;
    task traffic(input hot);
        integer len;
        begin
            {r_mon, r_ok, r_stuck, r_clash, max_clash} = 0;
            for (t = 0; t < 100; t = t + 1) for (k = 0; k < (hot ? 8 : 3); k = k + 1) begin
                night = t >= 50; req = 1; tick = 0;                 // second half: flashing mode
                rst_n = 1; #1; rst_n = 0; @(posedge clk); #1; rst_n = 1;
                for (n = 0; n < t; n = n + 1) begin tick = 1; @(posedge clk); #1; tick = 0; repeat (3) @(posedge clk); #1; end
                if (hot) h.\u_ctl.state [k] = !h.\u_ctl.state [k]; else b.\u_ctl.state [k] = !b.\u_ctl.state [k];
                clash = 0; seen = 0; night = 0; len = 0;
                for (n = 0; n < 200; n = n + 1) begin
                    tick = 1;
                    repeat (4) begin
                        @(posedge clk); #1; tick = 0;
                        m = hot ? mh : mb; s = hot ? sh : sb; w = hot ? wh : wb; f = hot ? fh : fb;
                        if (bad(m, s, w)) clash = clash + 1;
                    end
                    if (n >= 100) seen = seen | {m[0], s[0], w};
                end
                if (clash > 0) r_clash = r_clash + 1;
                if (clash > max_clash) max_clash = clash;
                if (f) r_mon = r_mon + 1; else if (seen == 3'b111) r_ok = r_ok + 1; else r_stuck = r_stuck + 1;
            end
            $display("  traffic light, %0s: %0d flips: %0d carried on normally, %0d stopped by the monitor, %0d stuck; conflicting lamps in %0d cases, for %0d clock(s) at most",
                     hot ? "one-hot (8 flops)" : "binary (3 flops)  ", r_mon + r_ok + r_stuck, r_ok, r_mon, r_stuck, r_clash, max_clash);
            if (r_stuck != 0 || max_clash > 1) begin errors = errors + 1; $display("ERROR the monitor must end every conflict within a clock"); end
        end
    endtask

    // ---- vending machine: state codes chosen by Yosys, and as written ---------------
    reg cv = 0, sv = 0, ca = 0, wr = 0; reg [1:0] ct = 0, si = 0; reg [2:0] wa = 0; reg [4:0] wd = 0;
    wire k1, k2, p1, p2, r1, r2; wire [3:0] m1, m2; wire [4:0] c1, c2; reg drop1 = 0, drop2 = 0;
    vm_default v1 (.clk(clk), .rst_n(rst_n), .tick(tick), .coin_valid(cv), .coin_type(ct), .coin_keep(k1), .coin_return(),
        .sel_valid(sv), .sel_item(si), .cancel(ca), .motor(m1), .drop(drop1), .pay_valid(p1), .pay_type(), .pay_ready(1'b1),
        .credit_o(c1), .msg(), .exact_only(), .svc_wr(wr), .svc_addr(wa), .svc_data(wd), .svc_ready(r1), .sales(), .box());
    vm_nofsm v2 (.clk(clk), .rst_n(rst_n), .tick(tick), .coin_valid(cv), .coin_type(ct), .coin_keep(k2), .coin_return(),
        .sel_valid(sv), .sel_item(si), .cancel(ca), .motor(m2), .drop(drop2), .pay_valid(p2), .pay_type(), .pay_ready(1'b1),
        .credit_o(c2), .msg(), .exact_only(), .svc_wr(wr), .svc_addr(wa), .svc_data(wd), .svc_ready(r2), .sales(), .box());
    task cyc(input integer c); repeat (c) begin @(posedge clk); #1; {cv, sv, ca, wr} = 0; end endtask
    task put(input [2:0] a, input [4:0] d); begin wr = 1; wa = a; wd = d; cyc(1); end endtask
    task vending(input hot);
        reg alive;
        begin
            r_ok = 0; r_stuck = 0;
            for (t = 0; t < 4; t = t + 1) for (k = 0; k < (hot ? 4 : 2); k = k + 1) begin
                tick = 0; drop1 = 0; drop2 = 0;
                rst_n = 1; #1; rst_n = 0; @(posedge clk); #1; rst_n = 1;
                for (i = 0; i < 4; i = i + 1) put(i, 9); for (i = 4; i < 7; i = i + 1) put(i, 9);
                cv = 1; ct = 2; cyc(1);                             // 20 rupees; t = state in which the bit flips
                if (t == 1 || t == 2) begin sv = 1; si = 0; cyc(1); end
                if (t == 2) cyc(1);
                if (t == 3) begin ca = 1; cyc(1); end
                if (hot) v1.state[k] = !v1.state[k]; else v2.state[k] = !v2.state[k];
                // now give it every chance: time, drops, cancel buttons, long waiting
                for (n = 0; n < 400; n = n + 1) begin
                    tick = 1; drop1 = m1 != 0 && n[2]; drop2 = m2 != 0 && n[2]; ca = n % 64 == 63; cyc(1);
                end
                drop1 = 0; drop2 = 0; ca = 1; cyc(12);
                cv = 1; ct = 0; @(posedge clk); #1; cv = 0; alive = hot ? k1 : k2;
                if (alive) r_ok = r_ok + 1; else r_stuck = r_stuck + 1;
            end
            $display("  vending machine, %0s: %0d flips: %0d working again, %0d dead until reset",
                     hot ? "recoded to one-hot by Yosys (4 flops)" : "codes as written (2 flops)           ", r_ok + r_stuck, r_ok, r_stuck);
            if (!hot && r_stuck != 0) begin errors = errors + 1; $display("ERROR two bits, four states: must always recover"); end
        end
    endtask

    initial begin
        traffic(0); traffic(1); vending(0); vending(1);
        if (errors == 0) $display("PASSED upset experiment"); else $display("FAILED upset experiment");
        $finish;
    end
endmodule
