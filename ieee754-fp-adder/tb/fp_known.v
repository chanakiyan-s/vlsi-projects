`timescale 1ns/1ps
// =============================================================================
// Float32 cases worked out by hand from the standard, on both architectures.
// They do not use fp_ref, so they also guard against a mistake in the model.
// =============================================================================
module fp_known (input wire go, output reg done);
    reg clk = 0;
    always #5 clk = go && !done && !clk;
    reg rst_n = 1, in_valid = 0, sub = 0; reg [31:0] a = 0, b = 0; reg [2:0] rm = 0;
    wire [1:0] ov; wire [31:0] r0, r1; wire [4:0] f0, f1;
    /* verilator lint_off PINCONNECTEMPTY */
    fp_adder #(.DUAL(0)) d0 (.clk(clk), .rst_n(rst_n), .in_valid(in_valid), .in_ready(), .a(a), .b(b),
        .sub(sub), .rm(rm), .out_valid(ov[0]), .out_ready(1'b1), .result(r0), .flags(f0));
    fp_adder #(.DUAL(1)) d1 (.clk(clk), .rst_n(rst_n), .in_valid(in_valid), .in_ready(), .a(a), .b(b),
        .sub(sub), .rm(rm), .out_valid(ov[1]), .out_ready(1'b1), .result(r1), .flags(f1));

    integer checks = 0, errors = 0, k;
    reg [1:0] seen;
    localparam ADD = 1'b0, SUB = 1'b1;
    localparam [2:0] RNE = 0, RTZ = 1, RDN = 2, RUP = 3, RMM = 4;
    localparam [4:0] OK = 0, NX = 5'b00001, OF = 5'b00101, NV = 5'b10000;
    localparam [31:0] ONE = 32'h3F800000, INF = 32'h7F800000, NAN = 32'h7FC00000, MAX = 32'h7F7FFFFF;

    task t(input [31:0] x, input op, input [31:0] y, input [2:0] m, input [31:0] er, input [4:0] ef);
        begin
            @(posedge clk) #1 a = x; b = y; sub = op; rm = m; in_valid = 1;
            @(posedge clk) #1 in_valid = 0; seen = 0;
            for (k = 0; k < 6; k = k + 1) begin
                if (ov[0]) begin seen[0] = 1; chk(r0, f0, er, ef, 0); end
                if (ov[1]) begin seen[1] = 1; chk(r1, f1, er, ef, 1); end
                @(posedge clk) #1;
            end
            checks = checks + 1;
            if (seen !== 2'b11) begin errors = errors + 1; $display("  ERROR known case: no result"); end
        end
    endtask
    task chk(input [31:0] r, input [4:0] f, input [31:0] er, input [4:0] ef, input d);
        begin
            checks = checks + 2;
            if (r !== er || f !== ef) begin
                errors = errors + 1;
                $display("  ERROR known case DUAL=%0d: %h %s %h rm=%0d gives %h flags %b, expected %h flags %b", d, a, sub ? "-" : "+", b, rm, r, f, er, ef);
            end
        end
    endtask

    initial begin
        done = 0; wait (go);
        #1 rst_n = 0; #20 rst_n = 1;
        // ordinary numbers
        t(ONE,          ADD, ONE,          RNE, 32'h40000000, OK);  // 1 + 1 = 2
        t(32'h3FC00000, ADD, 32'h40100000, RNE, 32'h40700000, OK);  // 1.5 + 2.25 = 3.75
        t(32'h41200000, SUB, 32'h40400000, RNE, 32'h40E00000, OK);  // 10 - 3 = 7
        t(32'h3DCCCCCD, ADD, 32'h3E4CCCCD, RNE, 32'h3E99999A, NX);  // 0.1 + 0.2
        t(32'h4B800000, ADD, ONE,          RNE, 32'h4B800000, NX);  // 2^24 + 1 is lost
        // a tie: 1 + half of the last bit
        t(ONE,          ADD, 32'h33800000, RNE, ONE,          NX);  // to even: down
        t(32'h3F800001, ADD, 32'h33800000, RNE, 32'h3F800002, NX);  // to even: up
        t(ONE,          ADD, 32'h33800000, RMM, 32'h3F800001, NX);
        t(ONE,          ADD, 32'h33800000, RTZ, ONE,          NX);
        t(ONE,          ADD, 32'h33800000, RUP, 32'h3F800001, NX);
        t(ONE,          ADD, 32'h33800000, RDN, ONE,          NX);
        t(32'hBF800000, SUB, 32'h33800000, RDN, 32'hBF800001, NX);
        t(ONE,          ADD, 32'h33800001, RNE, 32'h3F800001, NX);  // just above the tie
        // only the sticky bit knows that something was subtracted
        t(ONE,          SUB, 32'h00000001, RNE, ONE,          NX);
        t(ONE,          SUB, 32'h00000001, RTZ, 32'h3F7FFFFF, NX);
        t(ONE,          SUB, 32'h33000000, RNE, ONE,          NX);  // tie below 1.0
        t(ONE,          SUB, 32'h33800000, RNE, 32'h3F7FFFFF, OK);
        // rounding carries through the whole fraction: 1.99..9 -> 2
        t(32'h3FFFFFFF, ADD, 32'h33800000, RNE, 32'h40000000, NX);
        // massive cancellation
        t(32'h3F800001, SUB, ONE,          RNE, 32'h34000000, OK);  // 2^-23
        t(32'h40000000, SUB, 32'h3FFFFFFF, RNE, 32'h34000000, OK);
        // overflow
        t(MAX,          ADD, MAX,          RNE, INF,          OF);
        t(MAX,          ADD, MAX,          RTZ, MAX,          OF);
        t(MAX,          ADD, MAX,          RDN, MAX,          OF);
        t(32'hFF7FFFFF, SUB, MAX,          RDN, 32'hFF800000, OF);
        t(32'hFF7FFFFF, SUB, MAX,          RUP, 32'hFF7FFFFF, OF);
        t(MAX,          ADD, 32'h73000000, RNE, INF,          OF);  // + half of the last bit
        t(MAX,          ADD, 32'h72FFFFFF, RNE, MAX,          NX);  // slightly less
        // zeros
        t(ONE,          SUB, ONE,          RNE, 32'h00000000, OK);
        t(ONE,          SUB, ONE,          RDN, 32'h80000000, OK);
        t(32'h80000000, ADD, 32'h80000000, RNE, 32'h80000000, OK);  // -0 + -0 = -0
        t(32'h80000000, ADD, 32'h00000000, RNE, 32'h00000000, OK);  // -0 + +0 = +0
        // subnormals
        t(32'h00000001, ADD, 32'h00000001, RNE, 32'h00000002, OK);
        t(32'h00400000, ADD, 32'h00400000, RNE, 32'h00800000, OK);  // sum becomes normal
        t(32'h00800000, SUB, 32'h00000001, RNE, 32'h007FFFFF, OK);  // becomes subnormal
        t(32'h01000000, SUB, 32'h00FFFFFF, RNE, 32'h00000001, OK);
        // infinity and NaN
        t(INF,          ADD, 32'hFF7FFFFF, RNE, INF,          OK);
        t(ONE,          SUB, INF,          RNE, 32'hFF800000, OK);
        t(INF,          SUB, INF,          RNE, NAN,          NV);
        t(INF,          ADD, INF,          RNE, INF,          OK);
        t(NAN,          ADD, ONE,          RNE, NAN,          OK);  // quiet NaN: no flag
        t(ONE,          ADD, 32'h7F800001, RNE, NAN,          NV);  // signalling NaN
        t(32'hFFC12345, SUB, INF,          RDN, NAN,          OK);
        $display("  %0d float32 cases worked out by hand, on both architectures: %0d checks, %0d errors", checks / 5, checks, errors);
        done = 1;
    end
endmodule
