// =============================================================================
// Self-checking testbench for systolic_array
//  * directed tests: identity, all-max, all-min (signed corner cases)
//  * 200 random tests compared against a golden software model
// =============================================================================
`timescale 1ns/1ps
module tb_systolic_array;
    localparam N = 4, DW = 8, ACW = 32;

    reg                  clk = 0, rst_n = 0, start = 0;
    reg  [N*N*DW-1:0]    a_flat, b_flat;
    wire [N*N*ACW-1:0]   c_flat;
    wire                 busy, done;

    systolic_array #(.N(N), .DW(DW), .ACW(ACW)) dut (
        .clk(clk), .rst_n(rst_n), .start(start),
        .a_flat(a_flat), .b_flat(b_flat), .c_flat(c_flat),
        .busy(busy), .done(done));

    always #5 clk = ~clk;   // 100 MHz

    integer errors = 0, tests = 0;
    integer i, j, k, t, lat;

    function signed [DW-1:0] A; input integer r, c; A = a_flat[(r*N+c)*DW +: DW]; endfunction
    function signed [DW-1:0] B; input integer r, c; B = b_flat[(r*N+c)*DW +: DW]; endfunction

    task run_and_check;
        reg signed [ACW-1:0] exp, got;
        begin
            @(negedge clk) start = 1;
            @(negedge clk) start = 0;
            lat = 1;
            while (!done) begin @(negedge clk); lat = lat + 1; end
            tests = tests + 1;
            for (i = 0; i < N; i = i + 1)
                for (j = 0; j < N; j = j + 1) begin
                    exp = 0;
                    for (k = 0; k < N; k = k + 1) exp = exp + A(i,k) * B(k,j);
                    got = c_flat[(i*N+j)*ACW +: ACW];
                    if (got !== exp) begin
                        errors = errors + 1;
                        $display("  MISMATCH test %0d C[%0d][%0d] exp=%0d got=%0d", tests, i, j, exp, got);
                    end
                end
        end
    endtask

    initial begin
        $dumpfile("sim/systolic_array.vcd");
        $dumpvars(0, tb_systolic_array);
        a_flat = 0; b_flat = 0;
        repeat (3) @(negedge clk);
        rst_n = 1;

        // ---------- Directed: A = identity, B = ramp ----------
        for (i = 0; i < N; i = i + 1) for (j = 0; j < N; j = j + 1) begin
            a_flat[(i*N+j)*DW +: DW] = (i == j) ? 8'sd1 : 8'sd0;
            b_flat[(i*N+j)*DW +: DW] = i*N + j;
        end
        run_and_check;
        $display("[INFO] Identity test done, latency = %0d cycles", lat);

        // ---------- Directed: corner cases (-128 * -128) ----------
        a_flat = {N*N{8'h80}}; b_flat = {N*N{8'h80}}; run_and_check;
        a_flat = {N*N{8'h7F}}; b_flat = {N*N{8'h80}}; run_and_check;

        // ---------- Random ----------
        for (t = 0; t < 200; t = t + 1) begin
            for (i = 0; i < N*N; i = i + 1) begin
                a_flat[i*DW +: DW] = $random;
                b_flat[i*DW +: DW] = $random;
            end
            run_and_check;
        end

        if (errors == 0) $display("\n*** TEST PASSED : %0d matrix multiplications, 0 errors ***\n", tests);
        else             $display("\n*** TEST FAILED : %0d errors in %0d tests ***\n", errors, tests);
        $finish;
    end
endmodule
