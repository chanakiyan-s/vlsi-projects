// Runs arb_env for many sizes, one after the other, then the fairness
// comparison and a short scene for the waveform.
`timescale 1ns/1ps
module tb_rr_arbiter #(
    parameter CFGS = 7          // sizes per arbiter; `make sva` uses fewer
);
    reg clk = 0;
    always #5 clk = ~clk;

    localparam ENVS = 3 * CFGS;
    wire [ENVS:0] go;
    reg  go0 = 0;
    assign go[0] = go0;

    // per arbiter: 7 configurations of (N, LOCK)
    function integer cfg_n(input integer c);
        case (c) 0: cfg_n = 4; 1: cfg_n = 4; 2: cfg_n = 3; 3: cfg_n = 8;
                 4: cfg_n = 1; 5: cfg_n = 2; default: cfg_n = 16; endcase
    endfunction
    function integer cfg_lock(input integer c); cfg_lock = (c != 1); endfunction

    integer total_checks = 0, total_errors = 0;
    genvar gk, gc;
    generate
        for (gk = 0; gk < 3; gk = gk + 1) begin : kind
            for (gc = 0; gc < CFGS; gc = gc + 1) begin : cfg
                arb_env #(.KIND(gk), .N(cfg_n(gc)), .LOCK(cfg_lock(gc)), .SEED(gk*100 + gc + 1))
                    env (.clk(clk), .start(go[gk*CFGS + gc]), .done(go[gk*CFGS + gc + 1]));
                always @(posedge go[gk*CFGS + gc + 1]) begin
                    total_checks = total_checks + env.checks;
                    total_errors = total_errors + env.errors;
                end
            end
        end
    endgenerate

    // ---------------------------------------- fairness: same clients, three arbiters
    reg         rst_n = 0;
    reg  [3:0]  rf = 0, rq = 0, rw = 0;
    wire [3:0]  gf, gr, gw;
    wire [1:0]  ir, iw;
    wire        vr, vw;
    wire [11:0] w4 = {3'd1, 3'd1, 3'd2, 3'd4};      // requester 0 has weight 4
    prio_lsb    #(.N(4)) u_fix (.req(rf), .pick(gf));
    rr_arbiter  #(.N(4)) u_rr  (.clk(clk), .rst_n(rst_n), .req(rq), .accept(1'b1),
                                .gnt(gr), .gnt_idx(ir), .gnt_valid(vr));
    wrr_arbiter #(.N(4)) u_wrr (.clk(clk), .rst_n(rst_n), .weight(w4), .req(rw), .accept(1'b1),
                                .gnt(gw), .gnt_idx(iw), .gnt_valid(vw));
    integer cnt [0:2][0:3], wt [0:2][0:3], mw [0:2][0:3];
    integer a, i, k;
    reg [31:0] seed;
    reg [3:0] g, q, fresh;

    // xorshift32: our own generator, so every simulator sees the same stimulus.
    // A task and not a function: Verilator 5.020 crashes on nested functions
    // that change a module variable.
    task draw;
        begin
            seed = seed ^ (seed << 13);
            seed = seed ^ (seed >> 17);
            seed = seed ^ (seed << 5);
        end
    endtask

    task fairness(input integer load);
        begin
            @(negedge clk); rst_n = 0; rf = 0; rq = 0; rw = 0;
            @(negedge clk); rst_n = 1;
            for (a = 0; a < 3; a = a + 1) for (i = 0; i < 4; i = i + 1) begin
                cnt[a][i] = 0; wt[a][i] = 0; mw[a][i] = 0; end
            for (k = 0; k < 8000; k = k + 1) begin
                @(negedge clk);
                for (i = 0; i < 4; i = i + 1) begin draw; fresh[i] = (seed % 100) < load; end
                rf = (rf & ~gf_q) | fresh; rq = (rq & ~gr_q) | fresh; rw = (rw & ~gw_q) | fresh;
                #4;
                for (a = 0; a < 3; a = a + 1) begin
                    g = (a == 0) ? gf : (a == 1) ? gr : gw;
                    q = (a == 0) ? rf : (a == 1) ? rq : rw;
                    for (i = 0; i < 4; i = i + 1)
                        if (g[i]) begin cnt[a][i] = cnt[a][i] + 1; wt[a][i] = 0; end
                        else if (q[i]) begin
                            wt[a][i] = wt[a][i] + 1;
                            if (wt[a][i] > mw[a][i]) mw[a][i] = wt[a][i];
                        end
                end
                gf_q = gf; gr_q = gr; gw_q = gw;
            end
            $display("  each client asks with %0d%% chance per clock:", load);
            for (a = 0; a < 3; a = a + 1)
                $display("    %s transfers %5d %5d %5d %5d   longest wait %5d %5d %5d %5d clocks",
                    (a == 0) ? "fixed priority      " : (a == 1) ? "round robin         " : "weighted 4:2:1:1    ",
                    cnt[a][0], cnt[a][1], cnt[a][2], cnt[a][3], mw[a][0], mw[a][1], mw[a][2], mw[a][3]);
        end
    endtask
    reg [3:0] gf_q = 0, gr_q = 0, gw_q = 0;

    // ------------------------------------------------------------- waveform scene
    reg        s_rst_n = 0, s_accept = 0;
    reg  [3:0] s_req = 0;
    wire [3:0] rr_gnt, wrr_gnt;
    wire [1:0] rr_idx, wrr_idx;
    wire       rr_valid, wrr_valid;
    rr_arbiter  #(.N(4)) s_rr  (.clk(clk), .rst_n(s_rst_n), .req(s_req), .accept(s_accept),
                                .gnt(rr_gnt), .gnt_idx(rr_idx), .gnt_valid(rr_valid));
    wrr_arbiter #(.N(4)) s_wrr (.clk(clk), .rst_n(s_rst_n), .weight(w4), .req(s_req), .accept(s_accept),
                                .gnt(wrr_gnt), .gnt_idx(wrr_idx), .gnt_valid(wrr_valid));
    task s(input [3:0] r, input acc, input integer n);
        repeat (n) begin @(posedge clk); #1 s_req = r; s_accept = acc; end
    endtask

    initial begin
        if (!$test$plusargs("nodump")) begin
            $dumpfile("sim/rr_arbiter.vcd");
            $dumpvars(1, tb_rr_arbiter);
            $dumpvars(1, s_rr); $dumpvars(1, s_wrr);
        end
        // scene: all four ask, then a stall with a late arrival, then two ask
        s(4'b0000, 1'b0, 1); s_rst_n = 1;
        s(4'b1111, 1'b1, 9);
        s(4'b0000, 1'b0, 1);
        s(4'b1000, 1'b0, 2);
        s(4'b1111, 1'b0, 2);
        s(4'b1111, 1'b1, 2);
        s(4'b1010, 1'b1, 4);
        s(4'b0000, 1'b0, 1);
        $dumpoff;

        go0 = 1;
        wait (go[ENVS]);
        #1;
        $display("Fairness, 4 clients, 8000 clocks, receiver always ready:");
        seed = 32'hC0DE_0007;
        fairness(20); fairness(60); fairness(100);
        // printed numbers are also checked: with full load the split is exact
        for (i = 0; i < 4; i = i + 1) begin
            total_checks = total_checks + 3;
            if (cnt[0][i] != ((i == 0) ? 8000 : 0))                        total_errors = total_errors + 1;
            if (cnt[1][i] != 2000)                                         total_errors = total_errors + 1;
            if (cnt[2][i] != ((i == 0) ? 4000 : (i == 1) ? 2000 : 1000))   total_errors = total_errors + 1;
        end
        $display("TOTAL: %0d checks, %0d errors", total_checks, total_errors);
        if (total_errors == 0) $display("ALL TESTS PASSED");
        else                   $display("TEST FAILED");
        $finish;
    end

    initial begin #200_000_000; $display("TEST FAILED: timeout"); $finish; end
endmodule
