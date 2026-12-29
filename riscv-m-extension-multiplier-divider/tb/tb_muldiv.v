`timescale 1ns/1ps
// Runs the test environment for many configurations, one after another.
//   -Ptb_muldiv.FIRST=n -Ptb_muldiv.LAST=n  selects configurations
// Numbering: 36 combinations of MUL_ARCH, DIV_ARCH, SKIP, FUSE for each operand width.
module tb_muldiv;
    parameter FIRST = 0, LAST = 143;
    localparam N = LAST - FIRST + 1;
    wire [N:0] done;
    integer checks [0:N-1], errors [0:N-1], ops [0:N-1];
    assign done[0] = 1'b1;
    genvar g;
    generate for (g = 0; g < N; g = g + 1) begin : c
        localparam K = FIRST + g;
        localparam WI = K / 36;
        localparam X  = (WI == 0) ? 4 : (WI == 1) ? 6 : (WI == 2) ? 32 : 64;
        localparam W  = (WI == 0 || WI == 3) ? 1 : 0;
        wire f;
        integer ck, er, op;
        muldiv_env #(.XLEN(X), .MUL_ARCH((K/12) % 3), .DIV_ARCH((K/4) % 3), .SKIP((K/2) % 2), .FUSE(1 - K % 2),
            .WORD(W), .NRAND(WI < 2 ? 3000 : 12000), .EXHAUST(WI == 0 || (WI == 1 && (K % 2) == 0)),
            .SEED(K + 1)) e (.go(done[g]), .finished(f), .checks(ck), .errors(er), .ops(op));
        assign done[g+1] = f & done[g];
        always @(posedge f) begin
            checks[g] = ck; errors[g] = er; ops[g] = op;
            $display("XLEN=%2d MUL_ARCH=%0d DIV_ARCH=%0d SKIP=%0d FUSE=%0d : %7d operations %8d checks %0d errors",
                     X, (K/12) % 3, (K/4) % 3, (K/2) % 2, 1 - K % 2, op, ck, er);
            if (er != 0 && $test$plusargs("stop")) begin $display("TEST FAILED"); $finish; end
        end
    end endgenerate
    integer i, tc, te, to;
    initial begin
        wait (done[N]); #1;
        tc = 0; te = 0; to = 0;
        for (i = 0; i < N; i = i + 1) begin tc = tc + checks[i]; te = te + errors[i]; to = to + ops[i]; end
        $display("----------------------------------------------------------------");
        $display("%0d configurations, %0d operations, %0d checks, %0d errors", N, to, tc, te);
        if (te == 0) $display("TEST PASSED"); else $display("TEST FAILED");
        $finish;
    end
endmodule
