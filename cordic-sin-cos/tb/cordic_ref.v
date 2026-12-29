`timescale 1ns/1ps
// =============================================================================
// Reference model. It shares no code, constants or number format with the RTL:
// it works on 64-bit floating-point numbers and takes its constants from $atan
// and $sqrt. Floating point holds these values exactly, and $floor of a division
// by 2^i is what an arithmetic shift must do, so it predicts every output bit.
// It also gives the true sine and cosine and a proven limit for the error.
// =============================================================================
module cordic_ref #(parameter W = 16, PW = 16, N = 16, G = 6) ();
    localparam integer ZF = ((PW > W) ? PW : W) + G;
    real PI, ang [1:32], x0, one, limit, inv_gain;
    integer k;

    initial begin
        PI = 4.0 * $atan(1.0);
        inv_gain = 1.0;
        for (k = 1; k <= N; k = k + 1) begin
            ang[k]   = $floor($atan(2.0 ** (-k)) / (2.0 * PI) * 2.0 ** ZF + 0.5);
            inv_gain = inv_gain / $sqrt(1.0 + 2.0 ** (-2 * k));
        end
        one = 2.0 ** (W - 2);
        x0  = $floor(inv_gain * one * 2.0 ** G + 0.5);
        // Largest possible error, in output LSBs:
        limit = 0.5                                             // final rounding
              + one * $atan(2.0 ** (-N))                        // angle never reached
              + one * (N * 0.5) * 2.0 * PI / 2.0 ** ZF          // rounded angle constants
              + (N * $sqrt(2.0) + 0.5) / inv_gain / 2.0 ** G;   // bits lost in the shifts
    end

    // p is the angle as an integer, 2^PW = one turn
    task predict(input real p, output integer s, output integer c);
        real quarter, m, z, x, y, t, cr, sr;
        integer i, turn4;
        begin
            quarter = 2.0 ** (PW - 2);
            m     = $floor(p / quarter + 0.5);
            z     = (p - m * quarter) * 2.0 ** (ZF - PW);
            turn4 = $rtoi(m);
            x = x0; y = 0.0;
            for (i = 1; i <= N; i = i + 1) begin
                t = x;
                if (z >= 0.0) begin x = x - $floor(y / 2.0 ** i); y = y + $floor(t / 2.0 ** i); z = z - ang[i]; end
                else          begin x = x + $floor(y / 2.0 ** i); y = y - $floor(t / 2.0 ** i); z = z + ang[i]; end
            end
            cr = $floor(x / 2.0 ** G + 0.5);
            sr = $floor(y / 2.0 ** G + 0.5);
            case (turn4 % 4)
                0: begin c = $rtoi( cr); s = $rtoi( sr); end
                1: begin c = $rtoi(-sr); s = $rtoi( cr); end
                2: begin c = $rtoi(-cr); s = $rtoi(-sr); end
                default: begin c = $rtoi( sr); s = $rtoi(-cr); end
            endcase
        end
    endtask

    function real true_sin(input real p); true_sin = one * $sin(2.0 * PI * p / 2.0 ** PW); endfunction
    function real true_cos(input real p); true_cos = one * $cos(2.0 * PI * p / 2.0 ** PW); endfunction
endmodule
