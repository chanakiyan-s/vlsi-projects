`timescale 1ns/1ps
// Runs the test environment for the selected configurations at the same time.
module tb_sha256;
    parameter N_RANDOM = 30;
    parameter N_CHAIN  = 10;
    parameter MAX_LEN  = 130;
    parameter [11:0] CONFIGS = 12'hFFF;  // bit 4*log2(UNROLL) + 2*PRECOMP + CSA
    parameter MILLION  = 0;      // 1 = also hash a message of one million bytes

    wire [11:0] done;
    integer checks [0:11], errors [0:11], hashes [0:11];
    genvar u, p, c;
    generate
        for (u = 0; u < 3; u = u + 1) begin : g_u
            for (p = 0; p < 2; p = p + 1) begin : g_p
                for (c = 0; c < 2; c = c + 1) begin : g_c
                    localparam N = 4 * u + 2 * p + c;
                    wire [31:0] ck, er, ha;
                    if (CONFIGS[N]) begin : g_on
                    tb_env #(.UNROLL(1 << u), .PRECOMP(p), .CSA(c), .N_RANDOM(N_RANDOM), .N_CHAIN(N_CHAIN), .MAX_LEN(MAX_LEN),
                             .MILLION(MILLION))
                        env (.done(done[N]), .checks(ck), .errors(er), .hashes(ha));
                    end else begin : g_off
                        assign done[N] = 1'b1;
                        assign ck = 0;  assign er = 0;  assign ha = 0;
                    end
                    always @* begin checks[N] = ck; errors[N] = er; hashes[N] = ha; end
                end
            end
        end
    endgenerate

    // Waveform: the first message ("abc") on the default configuration
    generate
        if (CONFIGS[3]) begin : g_wave
            initial if ($test$plusargs("wave")) begin
                $dumpfile("sim/sha256.vcd");
                $dumpvars(0, g_u[0].g_p[1].g_c[1].g_on.env);
                #1500 $dumpoff;
            end
        end
    endgenerate

    integer k, tc, te, th;
    initial begin
        #1;
        wait (&done);
        #20;
        tc = 0; te = 0; th = 0;
        $display("UNROLL PRECOMP CSA   messages    checks  errors");
        for (k = 0; k < 12; k = k + 1) if (CONFIGS[k]) begin
            $display("%6d %7d %3d %10d %9d %7d", 1 << (k / 4), (k / 2) % 2, k % 2, hashes[k], checks[k], errors[k]);
            tc = tc + checks[k]; te = te + errors[k]; th = th + hashes[k];
        end
        $display("TOTAL: %0d messages, %0d checks, %0d errors", th, tc, te);
        if (te == 0 && tc > 0) $display("ALL TESTS PASSED"); else $display("TEST FAILED");
        $finish;
    end
endmodule
