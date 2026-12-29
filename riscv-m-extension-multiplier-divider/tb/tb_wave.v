`timescale 1ns/1ps
// Short demonstration for docs/waveform.png: DIV, REM on the same operands, DIV by 0, MUL,
// and a division that is flushed.
module tb_wave;
    reg clk = 0, rst_n = 0, flush = 0, req_valid = 0;
    reg [2:0] req_op = 0;
    reg [31:0] req_a = 0, req_b = 0;
    wire req_ready, resp_valid;
    wire [31:0] resp_data;
    wire [4:0] resp_tag;
    always #5 clk = ~clk;
    muldiv_unit #(.MUL_ARCH(2), .DIV_ARCH(0), .SKIP(1), .FUSE(1)) dut (.clk(clk), .rst_n(rst_n), .flush(flush),
        .req_valid(req_valid), .req_ready(req_ready), .req_op(req_op), .req_word(1'b0), .req_a(req_a), .req_b(req_b),
        .req_tag(5'd1), .resp_valid(resp_valid), .resp_ready(1'b1), .resp_data(resp_data), .resp_tag(resp_tag));
    task op(input [2:0] o, input [31:0] a, input [31:0] b);
        begin
            req_valid = 1; req_op = o; req_a = a; req_b = b; #1;
            while (!req_ready) begin @(posedge clk); #1; end
            @(posedge clk); #1 req_valid = 0;
        end
    endtask
    initial begin
        $dumpfile("sim/muldiv.vcd"); $dumpvars(0, tb_wave);
        #12 rst_n = 1; @(posedge clk); #1;
        op(4, -32'd100, 7);
        op(6, -32'd100, 7);
        op(4, 9, 0);
        op(0, 6, 7);
        op(5, 32'd200, 3);
        repeat (3) @(posedge clk); #1 flush = 1; @(posedge clk); #1 flush = 0;
        op(0, 6, 7);
        repeat (4) @(posedge clk);
        $finish;
    end
endmodule
