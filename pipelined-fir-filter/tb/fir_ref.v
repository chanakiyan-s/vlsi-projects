`timescale 1ns/1ps
// =============================================================================
// Reference model. Written from the formula, sharing nothing with the RTL:
//  - the convolution is a loop over the full list of samples since reset
//  - rounding uses division and remainder instead of bit tests
//  - clamping compares numbers instead of looking at sign bits
// =============================================================================
module fir_ref #(
    parameter N = 32, parameter DW = 16, parameter CW = 16,
    parameter [N*CW-1:0] COEFS = 0
);
    localparam MAXS = 1 << 18;
    reg signed [63:0] hist [0:MAXS-1];
    integer n = 0;                          // samples since reset
    integer ties = 0, sat_hi = 0, sat_lo = 0;

    function signed [63:0] coef(input integer k);
        reg [CW-1:0] c;
        begin
            c = COEFS >> (k*CW);
            coef = c;
            if (c >= (64'd1 << (CW-1))) coef = coef - (64'sd1 <<< CW);
        end
    endfunction
    reg signed [63:0] h [0:N-1];
    integer i;
    initial for (i = 0; i < N; i = i + 1) h[i] = coef(i);

    // returns {clamped, value}
    reg signed [63:0] acc, one, q, r, hi;
    task push(input signed [63:0] x, output reg signed [63:0] y, output reg clamped);
        integer k;
        begin
            hist[n] = x; n = n + 1;
            acc = 0;
            for (k = 0; k < N && k < n; k = k + 1) acc = acc + h[k] * hist[n-1-k];
            one = 64'sd1 <<< (CW-1);
            q = acc / one; r = acc % one;                       // truncates towards 0
            if (r < 0) begin r = r + one; q = q - 1; end        // now 0 <= r < one
            if (2*r == one) begin ties = ties + 1; if (q % 2 != 0) q = q + 1; end
            else if (2*r > one) q = q + 1;
            hi = (64'sd1 <<< (DW-1)) - 1;
            y = q; clamped = 0;
            if (q > hi)      begin y = hi;      clamped = 1; sat_hi = sat_hi + 1; end
            if (q < -hi - 1) begin y = -hi - 1; clamped = 1; sat_lo = sat_lo + 1; end
        end
    endtask
endmodule
