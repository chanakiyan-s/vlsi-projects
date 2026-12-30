`timescale 1ns/1ps
// Two cores share a line, then both want to write it. For docs/waveform.png
module tb_wave;
    reg clk = 0, rst_n = 0; always #5 clk = ~clk;
    reg [1:0] v = 0; reg [3:0] op = 0; reg [31:0] w = 0;
    wire [1:0] rdy, rv; wire [63:0] rd;
    wire mv, mwe, evv, evc; wire [1:0] evk; wire [27:0] ma, eva; wire [127:0] mwl; reg mrv = 0;
    mesi_system #(.N(2)) dut (.clk(clk), .rst_n(rst_n), .cpu_valid(v), .cpu_ready(rdy), .cpu_op(op), .cpu_addr({2{32'h40}}),
        .cpu_wdata({32'd1, 32'd1}), .cpu_wstrb(8'hFF), .cpu_rvalid(rv), .cpu_rdata(rd),
        .mem_valid(mv), .mem_ready(1'b1), .mem_we(mwe), .mem_addr(ma), .mem_wline(mwl), .mem_rvalid(mrv), .mem_rline(128'h10),
        .ev_valid(evv), .ev_core(evc), .ev_cmd(evk), .ev_addr(eva));
    always @(posedge clk) mrv <= mv && !mwe;
    wire       req0 = dut.req[0], req1 = dut.req[1];
    wire [1:0] cmd0 = dut.req_cmd[1:0], cmd1 = dut.req_cmd[3:2];
    // address 0x40 is line 4, which lives in set 4
    wire [2:0] state0 = dut.g_core[0].u_cache.state[14:12], state1 = dut.g_core[1].u_cache.state[14:12], bus = dut.u_bus.bs;
    wire       done0 = rv[0], done1 = rv[1];
    wire [31:0] rdata0 = rd[31:0], rdata1 = rd[63:32];
    task go(input [1:0] who, input [1:0] o); begin
        v <= who; op <= {o, o}; @(posedge clk); v <= 0;
        while (dut.g_core[0].u_cache.busy || dut.g_core[1].u_cache.busy || bus != 0 || v != 0) @(posedge clk);
    end endtask
    initial begin
        $dumpfile("sim/mesi.vcd"); $dumpvars(0, tb_wave);
        #22 rst_n = 1; repeat (2) @(posedge clk);
        go(2'b01, 0); go(2'b10, 0); go(2'b11, 2);
        repeat (4) @(posedge clk); $finish;
    end
endmodule
