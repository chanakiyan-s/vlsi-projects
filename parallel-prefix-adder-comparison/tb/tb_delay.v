// Gate-level simulation where every gate takes 1 ns. It shows WHEN the sum is ready,
// which plain RTL simulation hides. Needs the netlists that tools/delay.sh makes.
`timescale 1ns/1ps
module \$_AND_ (input A, B, output Y); assign #1 Y = A & B; endmodule
module \$_OR_  (input A, B, output Y); assign #1 Y = A | B; endmodule
module \$_XOR_ (input A, B, output Y); assign #1 Y = A ^ B; endmodule
module \$_NOT_ (input A, output Y);    assign #1 Y = ~A;    endmodule
module \$_MUX_ (input A, B, S, output Y); assign #1 Y = S ? B : A; endmodule

module tb_delay;
    localparam W = 32;
    parameter N = 5000;
    reg  [W-1:0] a = 0, b = 0;
    reg          cin = 0;
    wire [W-1:0] sum [0:8];
    wire         cout [0:8];
    genvar d;
    `define ADDER(K) prefix_adder_``K u``K (.clk(1'b0), .rst_n(1'b1), .in_valid(1'b1), .a(a), .b(b), \
        .cin(cin), .sub(1'b0), .out_valid(), .sum(sum[K]), .cout(cout[K]), .ovf(), .zero());
    `ADDER(0) `ADDER(1) `ADDER(2) `ADDER(3) `ADDER(4) `ADDER(5) `ADDER(6) `ADDER(7) `ADDER(8)

    wire [W-1:0] ripple = sum[0], skip = sum[1], brent_kung = sum[5], kogge_stone = sum[4];

    time    start;
    integer last [0:8], worst [0:8], errors = 0, i, k, n = 0;
    real    total [0:8], flips [0:8], needed;
    reg [W:0] prev = 0, r;
    function integer ones(input [W:0] x);
        integer j; begin ones = 0; for (j = 0; j <= W; j = j + 1) ones = ones + x[j]; end
    endfunction
    generate for (d = 0; d < 9; d = d + 1) begin : watch
        reg [W:0] old = 0;
        always @(sum[d] or cout[d]) begin
            last[d]  = $time - start;
            if (n > 0) flips[d] = flips[d] + ones(old ^ {cout[d], sum[d]});
            old = {cout[d], sum[d]};
        end
    end endgenerate

    task add(input [W-1:0] x, y, input c);
        begin
            start = $time; for (k = 0; k < 9; k = k + 1) last[k] = 0;
            a = x; b = y; cin = c;
            #100 r = {1'b0, x} + {1'b0, y} + c;
            for (k = 0; k < 9; k = k + 1) if ({cout[k], sum[k]} !== r) errors = errors + 1;
        end
    endtask
    reg [8*14:1] name [0:8];
    initial begin
        name[0] = "ripple"; name[1] = "carry-skip"; name[2] = "carry-select"; name[3] = "Sklansky"; name[4] = "Kogge-Stone";
        name[5] = "Brent-Kung"; name[6] = "Han-Carlson"; name[7] = "Ladner-Fischer"; name[8] = "Knowles";
        for (k = 0; k < 9; k = k + 1) begin total[k] = 0; flips[k] = 0; worst[k] = 0; end
        needed = 0;
        #100;
        if ($test$plusargs("vcd")) begin
            $dumpfile("sim/delay.vcd"); $dumpvars(1, tb_delay);
            add(32'hFFFFFFFE, 0, 0); add(32'hFFFFFFFE, 1, 1); #20 $finish(0);
        end
        // the   slowest seen: from "no carry" to a carry through all 32 bits, and back
        for (i = 0; i < 4; i = i + 1) begin
            add({W{1'b1}}, i[1] ? 1 : 0, i[0]);
            add({W{1'b1}}, 0, 0);
            add(32'h55555555, 32'hAAAAAAAA, i[0]);
            for (k = 0; k < 9; k = k + 1) if (last[k] > worst[k]) worst[k] = last[k];
        end
        for (i = 0; i < N; i = i + 1) begin
            prev = r; n = i;      // the first one only sets the start values
            add($urandom, $urandom, $urandom);
            if (i > 0) needed = needed + ones(prev ^ r);
            for (k = 0; k < 9; k = k + 1) begin
                if (i > 0) total[k] = total[k] + last[k];
                if (last[k] > worst[k]) worst[k] = last[k];
            end
        end
        $display("W=32, every gate takes 1 ns, %0d random additions, %0d errors", N, errors);
        $display("%-15s %14s %14s %26s", "", "  slowest seen", "random average", "output changes per change");
        $display("%-15s %11s ns %11s ns %26s", "", "", "", "that was really needed");
        for (k = 0; k < 9; k = k + 1)
            $display("%-15s %11d ns %11.1f ns %26.2f", name[k], worst[k], total[k] / (N-1), flips[k] / needed);
        if (errors != 0) $display("TEST FAILED");
        $finish(0);
    end
endmodule
