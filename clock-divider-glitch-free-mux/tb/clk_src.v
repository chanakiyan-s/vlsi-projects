`timescale 1ps/1ps
// Clock source with any high and low time, random jitter, and a stop control
module clk_src (output reg clk);
    integer hi = 5000, lo = 5000, jit = 0;
    reg stop = 1'b0;                    // freezes the clock at its present level
    initial begin
        clk = 1'b0; #($urandom_range(5000));
        forever begin
            #(lo + $urandom_range(jit)); wait (!stop); clk = 1'b1;
            #(hi + $urandom_range(jit)); wait (!stop); clk = 1'b0;
        end
    end
endmodule
