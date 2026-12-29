// Top testbench: exhaustive S-box check, then the full test list on four
// configurations (two S-box types, with and without decrypt hardware).
`timescale 1ns/1ps
module tb_aes128 #(
    parameter N_RANDOM = 120,     // random messages per configuration
    parameter N_CHAIN  = 200      // length of the encrypt chain
);
    reg clk = 0;
    always #5 clk = ~clk;

    // ---- S-boxes: all 512 input combinations of both versions
    reg        inv;
    reg  [7:0] x;
    wire [7:0] y_table, y_cf;
    aes_sbox #(.COMPOSITE(0)) u_t (.inv(inv), .x(x), .y(y_table));
    aes_sbox #(.COMPOSITE(1)) u_c (.inv(inv), .x(x), .y(y_cf));
    aes_ref ref_s ();
    integer i, sb_checks = 0, sb_errors = 0;
    reg [7:0] want;

    // ---- four complete DUTs
    reg         go = 0;
    wire [3:0]  fin;
    wire [31:0] chk [0:3], err [0:3];
    genvar g;
    generate
        for (g = 0; g < 4; g = g + 1) begin : e
            tb_env #(.COMPOSITE(1 - g % 2), .DECRYPT(1 - g / 2), .SEED(100 + g),
                     .N_RANDOM(N_RANDOM), .N_CHAIN(N_CHAIN)) env (
                .clk(clk), .go(go), .finished(fin[g]), .checks(chk[g]), .errors(err[g]));
        end
    endgenerate

    integer tot_c, tot_e;
    initial begin
        if ($test$plusargs("wave")) begin
            $dumpfile("sim/aes128.vcd");
            $dumpvars(3, e[0].env);
            #1300 $dumpoff;
        end
    end
    initial begin
        $timeformat(-9, 0, " ns", 0);
        #1;
        for (i = 0; i < 512; i = i + 1) begin
            {inv, x} = i[8:0];
            #1;
            want = inv ? ref_s.inv_sbox[x] : ref_s.sbox[x];
            sb_checks = sb_checks + 2;
            if (y_table !== want) sb_errors = sb_errors + 1;
            if (y_cf !== want) sb_errors = sb_errors + 1;
        end
        $display("  S-boxes: %0d checks (every input, both versions), %0d errors", sb_checks, sb_errors);
        go = 1;
        wait (&fin);
        tot_c = sb_checks + chk[0] + chk[1] + chk[2] + chk[3];
        tot_e = sb_errors + err[0] + err[1] + err[2] + err[3];
        $display("  Total: %0d checks, %0d errors", tot_c, tot_e);
        if (tot_e == 0) $display("*** ALL TESTS PASSED ***");
        else            $display("*** TEST FAILED: %0d errors ***", tot_e);
        $finish;
    end
    // +quick: stop at the first error (used by tools/bug_injection.sh)
    always @(posedge clk)
        if ($test$plusargs("quick") && sb_errors + err[0] + err[1] + err[2] + err[3] != 0 && go) begin
            $display("*** TEST FAILED: first error at %0t ***", $time);
            $finish;
        end
    initial begin
        #(300_000 + 1500 * N_RANDOM + 400 * N_CHAIN);
        $display("*** TEST FAILED: timeout ***");
        $finish;
    end
endmodule
