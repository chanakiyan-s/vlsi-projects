`timescale 1ns/1ps
// Short scene for docs/waveform.png. The checks are in mem_env, not here.
module wave_demo;
    reg clk = 0, rst_n = 0, req_valid = 0, req_we = 0; reg [2:0] req_addr = 0;
    reg [31:0] req_wdata = 0; reg [3:0] req_wstrb = 0;
    wire req_ready, rsp_valid, rsp_ce, rsp_ue; wire [31:0] rsp_rdata; wire [7:0] ce_count, ue_count;
    ecc_mem #(.DW(32), .AW(3), .CNTW(8)) dut (.clk(clk), .rst_n(rst_n), .init_done(), .req_valid(req_valid),
        .req_ready(req_ready), .req_we(req_we), .req_addr(req_addr), .req_wdata(req_wdata), .req_wstrb(req_wstrb),
        .rsp_valid(rsp_valid), .rsp_we(), .rsp_rdata(rsp_rdata), .rsp_ce(rsp_ce), .rsp_ue(rsp_ue),
        .scrub_en(1'b0), .scrub_gap(16'd0), .scrub_pass(), .inj_load(1'b0), .inj_mask(39'd0), .log_clr(1'b0),
        .ce_limit(8'd0), .ce_count(ce_count), .ue_count(ue_count), .log_valid(), .log_ue(), .log_scrub(),
        .log_addr(), .log_synd(), .irq_ce(), .irq_ue());
    task op(input w, input [2:0] a, input [31:0] d, input [3:0] s); reg r; begin
        req_valid = 1; req_we = w; req_addr = a; req_wdata = d; req_wstrb = s; r = 0;
        while (!r) begin @(negedge clk); r = req_ready; @(posedge clk); #1; end
        req_valid = 0; req_we = 0; req_wstrb = 0;
    end endtask
    integer i;
    initial begin
        for (i = 0; i < 60; i = i + 1) begin #5 clk = 1; #5 clk = 0; end
    end
    initial begin
        #12 rst_n = 1; #100 @(posedge clk); #1;
        op(1, 1, 32'hCAFE0001, 4'hF); op(1, 2, 32'h12345678, 4'hF);
        dut.u_ram.mem[1][4] = ~dut.u_ram.mem[1][4];                       // one bit flips
        op(0, 1, 0, 0); op(0, 2, 0, 0);
        repeat (3) @(posedge clk); #1;
        op(1, 2, 32'h0000AB00, 4'h2); op(0, 2, 0, 0);                     // partial write
        dut.u_ram.mem[1][4] = ~dut.u_ram.mem[1][4]; dut.u_ram.mem[1][9] = ~dut.u_ram.mem[1][9];
        op(0, 1, 0, 0);                                                    // two bits
    end
endmodule
