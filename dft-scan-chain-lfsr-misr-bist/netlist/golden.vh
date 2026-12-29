// Written by tools/fault_sim.py from the Python model.
localparam [15:0] GOLDEN = 16'h41e0;   // 1024 patterns
function [15:0] golden_for(input integer npat);
    case (npat)
        0: golden_for = 16'h0000;
        1: golden_for = 16'he3ce;
        2: golden_for = 16'h73e2;
        3: golden_for = 16'heefb;
        7: golden_for = 16'he876;
        16: golden_for = 16'heab2;
        64: golden_for = 16'h0938;
        100: golden_for = 16'h858f;
        256: golden_for = 16'h6c55;
        512: golden_for = 16'h5817;
        1024: golden_for = 16'h41e0;
        default: golden_for = 16'hxxxx;
    endcase
endfunction
