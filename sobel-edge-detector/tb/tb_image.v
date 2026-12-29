`timescale 1ns/1ps
// Sends one image file through the detector and writes the result to a file.
// Used by tools/check_opencv.py. Plusargs: W H IN OUT THR SHIFT L1
module tb_image;
    reg clk = 0, rst_n = 0; always #5 clk = ~clk;
    integer w, h, thr, sh, l1, n = 0, m = 0, fd;
    reg [8*200-1:0] fin, fout;
    reg [7:0] img [0:1048575];
    wire s_ready, m_valid, m_user, m_last, m_edge;
    wire [7:0] m_data; wire [1:0] m_dir; wire [2:0] err;
    reg run = 0;
    wire s_valid = run && n < w*h;
    sobel_edge #(.DW(8), .MAXW(640)) dut (.clk(clk), .rst_n(rst_n), .cfg_w(w[9:0]), .cfg_h(h[11:0]),
        .cfg_thr(thr[10:0]), .cfg_shift(sh[1:0]), .cfg_l1(l1[0]), .cfg_bin(1'b0),
        .s_valid(s_valid), .s_ready(s_ready), .s_data(img[n]), .s_user(n == 0), .s_last(n % w == w - 1),
        .m_valid(m_valid), .m_ready(1'b1), .m_data(m_data), .m_dir(m_dir), .m_edge(m_edge),
        .m_user(m_user), .m_last(m_last), .err(err));
    always @(posedge clk) if (run) begin
        if (s_valid && s_ready) n <= #1 n + 1;
        if (m_valid) begin $fwrite(fd, "%0d %0d %0d\n", m_data, m_dir, m_edge); m = m + 1; end
        if (m == w*h) begin $fclose(fd); $finish; end
    end
    initial begin
        if (!($value$plusargs("W=%d", w) && $value$plusargs("H=%d", h) && $value$plusargs("IN=%s", fin) &&
              $value$plusargs("OUT=%s", fout) && $value$plusargs("THR=%d", thr) && $value$plusargs("SHIFT=%d", sh) &&
              $value$plusargs("L1=%d", l1))) begin $display("missing plusargs"); $finish; end
        $readmemh(fin, img, 0, w*h - 1); fd = $fopen(fout, "w");
        repeat (3) @(negedge clk); rst_n = 1; @(negedge clk) run = 1;
        repeat (2*w*h + 4*w + 100) @(negedge clk);
        $display("TIMEOUT"); $finish;
    end
endmodule
