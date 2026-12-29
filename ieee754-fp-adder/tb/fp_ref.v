`timescale 1ns/1ps
// =============================================================================
// Reference model: adds with exact integers, then rounds once
// -----------------------------------------------------------------------------
// Every finite float is a whole number of "smallest subnormals". The model turns
// both inputs into such (very wide) integers and adds them without any error.
// There is no alignment, no guard or sticky bit and no near/far path, so it can't
// share a mistake with the RTL. For float64 the integers have over 2,100 bits.
// =============================================================================
module fp_ref #(
    parameter EW = 8,
    parameter FW = 23
);
    localparam W  = EW + FW + 1;
    localparam NB = (1 << EW) + FW + 4;
    localparam EMAX = (1 << EW) - 1;

    // facts about the last call, used for coverage
    reg     c_tie, c_sub, c_zero, c_ovf, c_carry_exp;
    integer c_msb;

    function is_nan (input [W-1:0] x); is_nan  = (&x[W-2:FW]) && (x[FW-1:0] != 0); endfunction
    function is_inf (input [W-1:0] x); is_inf  = (&x[W-2:FW]) && (x[FW-1:0] == 0); endfunction
    function is_snan(input [W-1:0] x); is_snan = is_nan(x) && !x[FW-1];            endfunction

    function [NB-1:0] to_int(input [W-1:0] x);
        integer e;
        begin
            e = x[W-2:FW];
            to_int = x[FW-1:0];
            if (e != 0) begin to_int[FW] = 1'b1; to_int = to_int << (e - 1); end
        end
    endfunction

    task calc(input [W-1:0] a, input [W-1:0] b0, input sub, input [2:0] rm,
              output [W-1:0] res, output [4:0] fl);
        reg [W-1:0]  b;
        reg [NB-1:0] ma, mb, m, kept, rem, half;
        reg          s, inc, nx, big;
        integer      top, k, e, ea, eb;
        begin
            b = b0; b[W-1] = b0[W-1] ^ sub;
            {c_tie, c_sub, c_zero, c_ovf, c_carry_exp} = 0; c_msb = -1;
            fl = 0; res = 0;
            if (is_nan(a) || is_nan(b) || (is_inf(a) && is_inf(b) && a[W-1] != b[W-1])) begin
                res[W-2:FW-1] = ~0;                              // positive quiet NaN
                fl[4] = is_snan(a) || is_snan(b) || !(is_nan(a) || is_nan(b));
            end
            else if (is_inf(a)) res = a;
            else if (is_inf(b)) res = b;
            else begin
                ma = to_int(a); mb = to_int(b);
                if (a[W-1] == b[W-1])  begin m = ma + mb; s = a[W-1]; end
                else if (ma > mb)      begin m = ma - mb; s = a[W-1]; end
                else if (mb > ma)      begin m = mb - ma; s = b[W-1]; end
                else                   begin m = 0;       s = (rm == 2); end
                if (m == 0) begin res[W-1] = s; c_zero = 1; end
                else begin
                    ea = a[W-2:FW]; eb = b[W-2:FW];
                    top = (ea > eb ? ea : eb) + FW + 1;          // no 1 can be above this
                    while (!m[top]) top = top - 1;
                    c_msb = top;
                    k = (top > FW) ? top - FW : 0;               // bits that do not fit
                    kept = m >> k;
                    rem  = m - (kept << k);
                    half = 0; if (k > 0) half[k-1] = 1'b1;
                    nx   = (rem != 0);
                    c_tie = nx && rem == half;
                    case (rm)
                        1:       inc = 0;
                        2:       inc = nx && s;
                        3:       inc = nx && !s;
                        4:       inc = nx && rem >= half;
                        default: inc = nx && (rem > half || (rem == half && kept[0]));
                    endcase
                    kept = kept + inc;
                    e = kept[FW] || kept[FW+1] ? k + 1 : 0;
                    if (kept[FW+1]) begin kept = kept >> 1; e = e + 1; c_carry_exp = 1; end
                    c_sub = (e == 0);
                    if (e >= EMAX) begin
                        c_ovf = 1; nx = 1; fl[2] = 1;
                        big = (rm == 1) || (rm == 2 && !s) || (rm == 3 && s);
                        res[W-2:FW] = ~0;
                        if (big) res[W-2:0] = res[W-2:0] - 1'b1;
                    end else begin
                        res[W-2:FW] = e; res[FW-1:0] = kept[FW-1:0];
                    end
                    res[W-1] = s;
                    fl[0] = nx;
                end
            end
        end
    endtask
endmodule
