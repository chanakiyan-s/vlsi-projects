`timescale 1ns/1ps
// =============================================================================
// Test of the oscillator. The model keeps its own phase as a 64-bit integer and
// takes one sample per accepted clock. Frequency, phase shift, enable, clear and
// out_ready change at random moments. No sample may be lost, repeated or bent.
// =============================================================================
module nco_env #(
    parameter PIPELINED = 1, AW = 32, W = 16, PW = 16, N = 16, G = 6, SAMPLES = 20000,
    parameter FILE = ""
)(input wire start, output reg done);
    reg clk = 0; always #5 if (!done) clk = ~clk;
    reg rst_n = 1, enable = 0, clear = 0, out_ready = 1;
    reg [AW-1:0] step = 0, offset = 0;
    wire out_valid; wire signed [W-1:0] sin, cos;
    cordic_nco #(.PIPELINED(PIPELINED), .AW(AW), .W(W), .PW(PW), .N(N), .G(G)) dut (.clk(clk), .rst_n(rst_n),
        .enable(enable), .clear(clear), .step(step), .offset(offset),
        .out_valid(out_valid), .out_ready(out_ready), .sin(sin), .cos(cos));
    cordic_ref #(.W(W), .PW(PW), .N(N), .G(G)) gold ();

    // When the core can accept is known from the outside: the pipeline whenever it
    // is not stuck, the iterative core by the same countdown as in tb_env.
    integer left = 0; reg held = 0;
    wire can = PIPELINED ? !(out_valid && !out_ready) : (left == 0 || (left == 1 && !(held && !out_ready)));
    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin left <= 0; held <= 0; end
        else begin
            if (!(held && !out_ready)) held <= (left == 1);
            if (enable && !clear && can) left <= N + 1;
            else if (left > 1 || (left == 1 && !(held && !out_ready))) left <= left - 1;
        end

    integer checks = 0, errors = 0, wr = 0, rd = 0, es, ec, i, fh = 0, taken = 0;
    reg [63:0] phase = 0, sum; reg [PW-1:0] fifo [0:63];
    localparam [63:0] TURN = 64'd1 << AW;
    task err(input [8*40-1:0] m); begin errors = errors + 1;
        if (errors <= 5) $display("  ERROR NCO %0s (pipelined=%0d) t=%0t", m, PIPELINED, $time);
        if ($test$plusargs("stop")) begin $display("*** TEST FAILED : stopped at the first error ***"); $finish; end end endtask
    always @(posedge clk) if (rst_n) begin
        if (out_valid === 1'b1 && out_ready) begin
            checks = checks + 2;
            if (rd == wr) err("sample without a phase");
            else begin
                gold.predict(fifo[rd % 64], es, ec); rd = rd + 1; taken = taken + 1;
                if (sin !== es[W-1:0]) err("wrong sin");
                if (cos !== ec[W-1:0]) err("wrong cos");
                if (fh != 0) $fdisplay(fh, "%0d %0d", sin, cos);
            end
        end
        if (clear) phase = 0;
        else if (enable && can) begin
            sum = (phase + offset) % TURN; fifo[wr % 64] = sum / (TURN >> PW); wr = wr + 1;
            phase = (phase + step) % TURN;
        end
    end

    task idle; begin enable = 0; clear = 0; out_ready = 1; repeat (3 * N + 9) @(posedge clk); #1;
        checks = checks + 1; if (rd != wr) err("samples missing"); end endtask
    initial begin
        done = 0; wait (start);
        #2 rst_n = 0; repeat (2) @(posedge clk); #1 rst_n = 1;
        // clean tone: 1021 periods in 16384 samples, for the spectrum
        if ($test$plusargs("vec") && FILE != "") fh = $fopen(FILE, "w");
        step = 32'd1021 << (AW - 14); enable = 1;
        while (wr < (PIPELINED ? 16384 : 500)) begin @(posedge clk); #1; end
        idle; if (fh != 0) begin $fclose(fh); fh = 0; end
        // everything changes at random
        for (i = 0; i < SAMPLES; i = i + 1) begin
            enable = ($urandom % 8 != 0); clear = ($urandom % 64 == 0); out_ready = ($urandom % 4 != 0);
            if ($urandom % 32 == 0) step = $random;
            if ($urandom % 32 == 0) offset = $random;
            if ($urandom % 200 == 0) step = ($urandom % 2) ? {AW{1'b1}} : 0;     // backwards by 1, and stopped
            @(posedge clk); #1;
        end
        idle;
        $display("  NCO %s | %6d samples | %8d checks, %0d errors", PIPELINED ? "pipelined" : "iterative", taken, checks, errors);
        done = 1;
    end
endmodule
