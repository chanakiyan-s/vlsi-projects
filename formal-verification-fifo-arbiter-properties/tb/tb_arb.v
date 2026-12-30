`timescale 1ns/1ps
// Self-checking testbench for rr_arbiter. The reference model works with integers
// and a modulo loop. The formal checker runs too.
module tb_arb;
    parameter N = 4, CLOCKS = 20000, SEED = 1;
    localparam SW = (N > 1) ? $clog2(N) : 1;
    reg clk = 0, rst_n = 0, accept = 0;
    reg  [N-1:0] req = 0;
    reg  [SW-1:0] watch = 0;
    wire [N-1:0] gnt;
    always #5 clk = ~clk;

    rr_arbiter #(.N(N)) dut (.clk(clk), .rst_n(rst_n), .req(req), .accept(accept), .gnt(gnt));
    arb_checker #(.N(N)) chk (.clk(clk), .rst_n(rst_n), .req(req), .gnt(gnt), .accept(accept),
        .watch(watch), .last(), .p_gnt(), .waited());

    integer errors = 0, checks = 0, clocks = 0, seed = SEED;
    integer m_last = N - 1, m_held = -1, win, i, k, p_req, p_acc, worst = 0;
    integer wait_n [0:N-1];
    reg [N-1:0] want;

    task step(input [N-1:0] r, input a, input rn);
        begin
            @(negedge clk);
            req = r; accept = a; rst_n = rn;
            if (!rn) watch = $urandom(seed) % N;         // constant between two resets
            #4;
            clocks = clocks + 1;
            if (rn) begin
                win = -1;
                if (m_held >= 0 && r[m_held]) win = m_held;
                for (k = 1; k <= N; k = k + 1)
                    if (win < 0 && r[(m_last + k) % N]) win = (m_last + k) % N;
                want = 0; if (win >= 0) want[win] = 1;
                checks = checks + 1;
                if (gnt !== want) begin
                    if (errors < 5) $display("ERROR clock %0d: req=%b gnt=%b, expected %b", clocks, r, gnt, want);
                    errors = errors + 1;
                    if ($test$plusargs("stop")) begin $display("TB FAILED at clock %0d", clocks); $finish; end
                end
                for (i = 0; i < N; i = i + 1)
                    if (!r[i] || (win == i && a)) wait_n[i] = 0;
                    else if (win >= 0 && a) begin
                        wait_n[i] = wait_n[i] + 1;
                        if (wait_n[i] > worst) worst = wait_n[i];
                    end
                m_held = (win >= 0 && !a) ? win : -1;
                if (win >= 0 && a) m_last = win;
            end else begin
                m_last = N - 1; m_held = -1;
                for (i = 0; i < N; i = i + 1) wait_n[i] = 0;
            end
        end
    endtask

    initial begin
        if ($test$plusargs("vcd")) begin $dumpfile("sim/arb.vcd"); $dumpvars(0, tb_arb); end
        step(0, 0, 0); step({N{1'b1}}, 1, 0);
        repeat (2 * N + 1) step({N{1'b1}}, 1, 1);        // everybody asks
        for (i = 0; i < N; i = i + 1) begin
            step(1 << i, 0, 1);                          // i is granted but stalled
            repeat (2) step({N{1'b1}}, 0, 1);            // others arrive: the grant must stay
            step({N{1'b1}} ^ (1 << i), 0, 1);            // i gives up
            step({N{1'b1}}, 1, 1);
        end
        while (clocks < CLOCKS) begin
            p_req = $urandom(seed) % 101; p_acc = $urandom(seed) % 101;
            repeat (64) begin
                for (i = 0; i < N; i = i + 1) want[i] = ($urandom(seed) % 100 < p_req);
                // a waiting requester keeps asking most of the time
                step(want | ($urandom(seed) % 4 != 0 ? req & ~(accept ? gnt : {N{1'b0}}) : {N{1'b0}}),
                     $urandom(seed) % 100 < p_acc, $urandom(seed) % 200 != 0);
            end
        end
        $display("arbiter N=%0d: %0d clocks, longest wait %0d transfers, %0d checks, %0d errors",
                 N, clocks, worst, checks, errors);
        if (errors == 0 && worst == N - 1) $display("TB PASSED");
        else $display("TB FAILED");
        $finish;
    end
endmodule
