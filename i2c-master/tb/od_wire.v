`timescale 1ns/1ps
// Open-drain wire with a pull-up resistor: falls in 20 ns, needs t_rise ns to
// rise. A release shorter than the rise time never gets to the high level.
module od_wire (input wire up, input wire [31:0] t_rise, output reg line);
    reg settled;
    initial line = 1'b1;
    always begin
        wait (up !== line && up !== 1'bx);
        settled = 0;
        fork : race
            begin if (up) #(t_rise); else #20; settled = 1; disable race; end
            begin @(up); disable race; end
        join
        if (settled) line = up;
    end
endmodule
