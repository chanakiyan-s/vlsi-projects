// Speed seen by two kinds of masters: one that waits for each burst to finish and
// one that keeps several bursts open. Percent of one word per clock.
`timescale 1ns/1ps
module tb_perf;
    axi_env #(.CFG(0)) e ();
    integer len, open, n, k, t0, pr, pw;
    initial begin
        e.on = 1; e.reset; e.fill;
        $display("64-bit bus, 1 to 4 bursts open, percent of one word per clock (read / write)");
        for (len = 1; len <= 256; len = len * 4)
            for (open = 1; open <= 4; open = open * 2) begin
                n = 2048 / len; if (n > 256) n = 256;
                e.idle; e.n_r = 0; t0 = e.cyc;
                for (k = 0; k < n; k = k + 1) begin
                    while (e.r_n - e.rt_p >= open) e.tick;
                    e.post_r(k, 0, len - 1, 3, 2'b01, 0);
                end
                e.idle; pr = 100 * n * len / (e.t_r_last - e.r_tar[e.r_n - n] + 1);
                t0 = e.w_n; k = e.cyc;
                e.n_b = 0;
                for (k = 0; k < n; k = k + 1) begin
                    while (e.w_n - e.b_p >= open) e.tick;
                    e.post_w(k, 0, len - 1, 3, 2'b01, 0, 1, 0);
                end
                e.idle; pw = 100 * (n - 1) * len / (e.t_b_last - e.t_b_first);
                $display("burst %3d, %0d open: %3d / %3d", len, open, pr, n > 1 ? pw : 0);
            end
        $finish(0);
    end
endmodule
