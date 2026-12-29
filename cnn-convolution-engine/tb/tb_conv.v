// Runs the same tests on six configurations.
`timescale 1ns/1ps
`ifndef NR
`define NR 150
`endif
module tb_conv;
    localparam N = 6;
    wire [N-1:0] fin;

    wire [31:0] c0, c1, c2, c3, c4, c5, e0, e1, e2, e3, e4, e5;

    cnn_env #(.PO(4), .MAXCIN(32), .MAXCOUT(32), .SEED(11), .NRAND(`NR)) a (1'b1,    fin[0], c0, e0);
    cnn_env #(.PO(1), .MAXCIN(16), .MAXCOUT(16), .LBD(256),  .WDEPTH(256), .PLD(64),  .SEED(22), .NRAND(`NR)) b (fin[0], fin[1], c1, e1);
    cnn_env #(.PO(2), .MAXCIN(5),  .MAXCOUT(11), .LBD(64),   .WDEPTH(30),  .PLD(40),  .SEED(33), .NRAND(`NR)) c (fin[1], fin[2], c2, e2);
    cnn_env #(.PO(8), .MAXCIN(20), .MAXCOUT(24), .LBD(300),  .WDEPTH(50),  .PLD(100), .SEED(44), .NRAND(`NR)) d (fin[2], fin[3], c3, e3);
    cnn_env #(.PO(16),.MAXCIN(8),  .MAXCOUT(48), .LBD(128),  .WDEPTH(24),  .PLD(256), .SEED(55), .NRAND(`NR)) e (fin[3], fin[4], c4, e4);
    cnn_env #(.PO(1), .MAXCIN(1),  .MAXCOUT(1),  .LBD(16),   .WDEPTH(2),   .PLD(8),   .SEED(66), .NRAND(`NR)) f (fin[4], fin[5], c5, e5);

    initial begin
        if ($test$plusargs("wave")) begin
            $dumpfile("sim/conv.vcd");
            $dumpvars(0, a);
            #60000 $dumpoff;
        end
    end
    always @(posedge |{e0 > 20, e1 > 20, e2 > 20, e3 > 20, e4 > 20, e5 > 20}) begin
        $display("TEST FAILED (stopped early)");
        $finish;
    end
    initial begin
        wait (&fin);
        $display("TOTAL: %0d checks, %0d errors", c0+c1+c2+c3+c4+c5, e0+e1+e2+e3+e4+e5);
        if (e0+e1+e2+e3+e4+e5 == 0) $display("ALL TESTS PASSED");
        else                        $display("TEST FAILED");
        $finish;
    end
endmodule
