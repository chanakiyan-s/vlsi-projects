`timescale 1ns/1ps
// A short scene for docs/waveform.png. It checks nothing.
// Two 4-flit packets arrive together, one on Local and one on West, and both
// want to go East. They share the wire flit by flit on two VCs. The receiver
// returns its credits late, so the credit counters can be seen going down.
module tb_wave;
    reg clk = 0, rst_n = 0; always #5 clk = ~clk;
    reg  [4:0] iv = 0; reg [169:0] fl = 0; reg [9:0] oc = 0;
    wire [4:0] ov, ovc; wire [169:0] of; wire [9:0] ic;
    noc_router #(.V(2), .D(4)) dut (.clk(clk), .rst_n(rst_n), .my_x(2'd1), .my_y(2'd1),
        .in_valid(iv), .in_vc(5'd0), .in_flit(fl), .in_credit(ic),
        .out_valid(ov), .out_vc(ovc), .out_flit(of), .out_credit(oc));
    wire        local_valid = iv[0], west_valid = iv[4], east_valid = ov[2], east_vc = ovc[2];
    wire [15:0] local_data = fl[0 +: 16], west_data = fl[4*34 +: 16], east_data = of[2*34 +: 16];
    wire        east_head = of[2*34+32], east_tail = of[2*34+33];
    wire [1:0]  east_credit = oc[5:4];
    wire [2:0]  credit_vc0 = dut.out[2].u_out.st[0].credit, credit_vc1 = dut.out[2].u_out.st[1].credit;
    integer k; reg [15:0] d; reg [1:0] p1 = 0, p2 = 0;
    always @(posedge clk) begin         // each credit comes back 3 clocks later
        p1 <= (rst_n && ov[2]) ? (2'b01 << ovc[2]) : 2'b00;
        p2 <= p1;
        oc[5:4] <= p2;
    end
    initial begin
        $dumpfile("sim/noc_router.vcd"); $dumpvars(0, tb_wave);
        repeat (2) @(posedge clk); #1 rst_n = 1; @(posedge clk);
        for (k = 0; k < 4; k = k + 1) begin
            // head: destination x = 2, y = 1. The letter in the data names the source.
            d = (k == 0) ? 16'hA006 : 16'hA000 + k;
            iv <= 5'b10001;
            fl[0 +: 34]    <= {k == 3, k == 0, 16'd0, d};
            fl[4*34 +: 34] <= {k == 3, k == 0, 16'd0, d + 16'h1000};
            @(posedge clk);
        end
        iv <= 0; repeat (14) @(posedge clk); $finish;
    end
endmodule
