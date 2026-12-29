`timescale 1ns/1ps
// Simulation stand-in for rtl/sync_2ff.v. When the input has changed since the
// last clock edge, a real synchroniser may take the new value now or one clock
// later. Ordinary simulation always takes it now; this model picks at random.
module sync_2ff (input wire clk, input wire rst_n, input wire d, output reg q);
    reg meta, d_old;
    integer delays = 0;
    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin meta <= 1'b0; q <= 1'b0; d_old <= 1'b0; end
        else begin
            d_old <= d;
            q     <= meta;
            if (d !== d_old && $urandom_range(1)) begin meta <= d_old; delays = delays + 1; end
            else meta <= d;
        end
endmodule
