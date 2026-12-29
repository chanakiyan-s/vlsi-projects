// Runs layers from a text file and writes every output value and the clock count.
// The Python scripts in tools/ use it to compare the RTL with other software.
`timescale 1ns/1ps
`ifndef PO
`define PO 4
`endif
module tb_files;
    localparam PO = `PO, LNW = (PO > 1) ? $clog2(PO) : 1;
    reg clk = 0, rst_n = 0;
    always #5 clk = ~clk;

    reg              start = 0, wt_we = 0, q_we = 0, s_valid = 0;
    wire             busy, done, s_ready, m_valid, m_last;
    wire [1:0]       err;
    integer          W, H, CI, CO, PAD, S2, DW, PL, ZI, ZO, AMIN, AMAX, NIMG, GAPS;
    reg  [LNW-1:0]   wt_lane;
    reg  [11:0]      wt_addr;
    reg  [71:0]      wt_data;
    reg  [5:0]       q_addr;
    reg  [53:0]      q_data;
    reg  signed [7:0] s_data;
    wire signed [7:0] m_data;
    reg              s_last = 0, m_ready = 1;

    conv_engine #(.PO(PO), .MAXCIN(64), .MAXCOUT(64), .LBD(4096), .WDEPTH(4096), .PLD(2048)) dut (
        .clk(clk), .rst_n(rst_n), .start(start), .busy(busy), .done(done), .err(err),
        .cfg_w(W[11:0]), .cfg_h(H[11:0]), .cfg_cin(CI[6:0]), .cfg_cout(CO[6:0]), .cfg_pad(PAD[0]),
        .cfg_stride2(S2[0]), .cfg_dw(DW[0]), .cfg_pool(PL[0]), .cfg_zp_in(ZI[7:0]),
        .cfg_zp_out(ZO[7:0]), .cfg_act_min(AMIN[7:0]), .cfg_act_max(AMAX[7:0]),
        .wt_we(wt_we), .wt_lane(wt_lane), .wt_addr(wt_addr), .wt_data(wt_data),
        .q_we(q_we), .q_addr(q_addr), .q_data(q_data),
        .s_valid(s_valid), .s_ready(s_ready), .s_data(s_data), .s_last(s_last),
        .m_valid(m_valid), .m_ready(m_ready), .m_data(m_data), .m_last(m_last));

    integer fi, fo, r, i, o, c, n, v, img, cyc = 0, t0;
    integer lcg = 1;
    reg     took;
    always @(posedge clk) cyc = cyc + 1;
    always @(posedge clk) if (m_valid && m_ready) $fwrite(fo, "%0d\n", m_data);
    always @(negedge clk) begin
        lcg = lcg * 1103515245 + 12345;
        m_ready = !GAPS || lcg[20];
    end

    initial begin
        fi = $fopen("obj_dir/jobs.txt", "r");
        fo = $fopen("obj_dir/out.txt", "w");
        repeat (3) @(negedge clk);
        rst_n = 1;
        r = $fscanf(fi, "%d %d %d %d %d %d %d %d", W, H, CI, CO, PAD, S2, DW, PL);
        while (r == 8) begin
            r = $fscanf(fi, "%d %d %d %d %d %d", ZI, ZO, AMIN, AMAX, NIMG, GAPS);
            for (o = 0; o < (DW ? 1 : CO); o = o + 1) for (c = 0; c < CI; c = c + 1) begin
                @(negedge clk);
                r = $fscanf(fi, "%h", wt_data);
                wt_we = 1; wt_lane = LNW'(o % PO); wt_addr = 12'((o / PO) * CI + c);
            end
            @(negedge clk); wt_we = 0;
            for (o = 0; o < CO; o = o + 1) begin
                r = $fscanf(fi, "%h", q_data);
                q_we = 1; q_addr = o[5:0];
                @(negedge clk);
            end
            q_we = 0;
            n = W*H*CI;
            for (img = 0; img < NIMG; img = img + 1) begin
                start = 1; @(posedge clk); t0 = cyc;
                @(negedge clk); start = 0;
                i = 0; took = 1;
                while (!done) begin
                    if (took && i < n) begin
                        r = $fscanf(fi, "%d", v);
                        s_data = v[7:0];
                        s_last = (i == n-1);
                    end
                    s_valid = (i < n);
                    @(posedge clk);
                    took = s_valid && s_ready;
                    if (took) i = i + 1;
                    @(negedge clk);
                end
                s_valid = 0;
                if (err != 0) $fwrite(fo, "error %0d\n", err);
                $fwrite(fo, "cycles %0d\n", cyc - t0);
            end
            r = $fscanf(fi, "%d %d %d %d %d %d %d %d", W, H, CI, CO, PAD, S2, DW, PL);
        end
        $fclose(fo);
        $finish;
    end
endmodule
