// Written by tools/make_poly.py. Primitive polynomials without the top term:
// bit i set means x^i is present.
function [31:0] prim_poly(input integer w);
    case (w)
         2: prim_poly = 32'h00000003; // x^2 + x + 1
         3: prim_poly = 32'h00000003; // x^3 + x + 1
         4: prim_poly = 32'h00000003; // x^4 + x + 1
         5: prim_poly = 32'h00000005; // x^5 + x^2 + 1
         6: prim_poly = 32'h00000003; // x^6 + x + 1
         7: prim_poly = 32'h00000003; // x^7 + x + 1
         8: prim_poly = 32'h00000087; // x^8 + x^7 + x^2 + x + 1
         9: prim_poly = 32'h00000011; // x^9 + x^4 + 1
        10: prim_poly = 32'h00000009; // x^10 + x^3 + 1
        11: prim_poly = 32'h00000005; // x^11 + x^2 + 1
        12: prim_poly = 32'h00000107; // x^12 + x^8 + x^2 + x + 1
        13: prim_poly = 32'h00000027; // x^13 + x^5 + x^2 + x + 1
        14: prim_poly = 32'h00001007; // x^14 + x^12 + x^2 + x + 1
        15: prim_poly = 32'h00000003; // x^15 + x + 1
        16: prim_poly = 32'h0000100b; // x^16 + x^12 + x^3 + x + 1
        17: prim_poly = 32'h00000009; // x^17 + x^3 + 1
        18: prim_poly = 32'h00000081; // x^18 + x^7 + 1
        19: prim_poly = 32'h00000027; // x^19 + x^5 + x^2 + x + 1
        20: prim_poly = 32'h00000009; // x^20 + x^3 + 1
        21: prim_poly = 32'h00000005; // x^21 + x^2 + 1
        22: prim_poly = 32'h00000003; // x^22 + x + 1
        23: prim_poly = 32'h00000021; // x^23 + x^5 + 1
        24: prim_poly = 32'h00000087; // x^24 + x^7 + x^2 + x + 1
        25: prim_poly = 32'h00000009; // x^25 + x^3 + 1
        26: prim_poly = 32'h00000047; // x^26 + x^6 + x^2 + x + 1
        27: prim_poly = 32'h00000027; // x^27 + x^5 + x^2 + x + 1
        28: prim_poly = 32'h00000009; // x^28 + x^3 + 1
        29: prim_poly = 32'h00000005; // x^29 + x^2 + 1
        30: prim_poly = 32'h00800007; // x^30 + x^23 + x^2 + x + 1
        31: prim_poly = 32'h00000009; // x^31 + x^3 + 1
        32: prim_poly = 32'h00400007; // x^32 + x^22 + x^2 + x + 1
        default: prim_poly = 32'd0;
    endcase
endfunction
