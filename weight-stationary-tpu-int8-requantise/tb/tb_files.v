`timescale 1ns/1ps
// Runs a program written by tools/rtl.py. One command per line:
//   0 addr word            write the unified buffer
//   1 addr word            write a weight word
//   2 addr col word        write bias and scale
//   3 in out wt q m kb pb zp lo hi    queue a layer
//   4                      wait until everything is done, print the clocks since the first command
//   5 addr count           print buffer words
`ifndef N
`define N 8
`endif
`ifndef FAST
`define FAST 1
`endif
module tb_files;
    localparam N = `N, UAW = 8, WAW = 9, QAW = 5, MAW = 6, BW = 6;
    reg clk = 0, rst_n = 0;
    always #5 clk = ~clk;
    reg                  ub_we = 0, ub_re = 0, wt_we = 0, q_we = 0, cmd_valid = 0;
    reg  [31:0]          a, b, v [0:9];
    reg  [8*N-1:0]       w;
    wire                 wready, rready, rvalid, cmd_ready, busy, done, err;
    wire [8*N-1:0]       rdata;
    tpu_top #(.N(N), .FAST(`FAST), .UAW(UAW), .WAW(WAW), .QAW(QAW), .MAW(MAW), .BW(BW)) dut (
        .clk(clk), .rst_n(rst_n), .ub_we(ub_we), .ub_wready(wready), .ub_waddr(a[UAW-1:0]), .ub_wdata(w),
        .ub_re(ub_re), .ub_rready(rready), .ub_raddr(a[UAW-1:0]), .ub_rvalid(rvalid), .ub_rdata(rdata),
        .wt_we(wt_we), .wt_waddr(a[WAW-1:0]), .wt_wdata(w),
        .q_we(q_we), .q_waddr(a[QAW-1:0]), .q_wcol(b[$clog2(N)-1:0]), .q_wdata(w[53:0]),
        .cmd_valid(cmd_valid), .cmd_ready(cmd_ready), .cmd_in(v[0][UAW-1:0]), .cmd_out(v[1][UAW-1:0]),
        .cmd_wt(v[2][WAW-1:0]), .cmd_q(v[3][QAW-1:0]), .cmd_m(v[4][MAW:0]), .cmd_kb(v[5][BW-1:0]),
        .cmd_pb(v[6][BW-1:0]), .cmd_zp(v[7][7:0]), .cmd_lo(v[8][7:0]), .cmd_hi(v[9][7:0]),
        .busy(busy), .done(done), .err(err));

    integer f, op, r, i, cyc = 0, t0 = 0, t1 = 0, waiting = 0;
    always @(posedge clk) begin
        cyc <= cyc + 1;
        if (cmd_valid && cmd_ready) begin
            if (waiting == 0) t0 = cyc;
            waiting = waiting + 1;
        end
        if (done) begin
            t1 = cyc;
            waiting = waiting - 1;
            if (err) $display("REFUSED");
        end
    end
    reg [1023:0] name;
    initial begin
        r = $value$plusargs("prog=%s", name);
        f = $fopen(name, "r");
        repeat (3) @(negedge clk);
        rst_n = 1;
        r = $fscanf(f, "%d", op);
        while (r == 1) begin                // inputs change at the falling edge
            @(negedge clk);
            case (op)
                0: begin r = $fscanf(f, "%d %h", a, w); ub_we = 1; @(negedge clk); ub_we = 0; end
                1: begin r = $fscanf(f, "%d %h", a, w); wt_we = 1; @(negedge clk); wt_we = 0; end
                2: begin r = $fscanf(f, "%d %d %h", a, b, w); q_we = 1; @(negedge clk); q_we = 0; end
                3: begin
                       for (i = 0; i < 10; i = i + 1) r = $fscanf(f, "%d", v[i]);
                       cmd_valid = 1;
                       while (!cmd_ready) @(negedge clk);
                       @(negedge clk) cmd_valid = 0;
                   end
                4: begin while (waiting != 0) @(negedge clk); $display("clocks %0d", t1 - t0); end
                default: begin
                       r = $fscanf(f, "%d %d", a, b);
                       for (i = 0; i < b; i = i + 1) begin
                           ub_re = 1; @(negedge clk); ub_re = 0;
                           $display("%h", rdata);
                           a = a + 1;
                       end
                   end
            endcase
            r = $fscanf(f, "%d", op);
        end
        $finish;
    end
endmodule
