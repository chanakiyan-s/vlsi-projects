`timescale 1ns/1ps
// =============================================================================
// Top of the self-checking testbench
//  +wave writes sim/sdram.vcd (a short demo), +quick runs less traffic and stops
//  at the first configuration that fails
// =============================================================================
module tb_sdram;
    localparam N = 12;
    reg  [N:0] go = 0;
    wire [N:0] d;
    wire mc_done, ru_done;
    assign d[0] = mc_done && ru_done;
    tb_model_check  mc (go[0], mc_done);
    tb_refresh_unit ru (go[0], ru_done);
    //          MHz: 100             256 Mbit x16 geometry unless noted
    sdram_env #(.SEED(1))                                                               e1  (go[1],  d[1]);
    sdram_env #(.CLK_PS(7500), .CL(3), .BL(8), .SEED(2))                                e2  (go[2],  d[2]);
    sdram_env #(.BL(1), .OPEN_PAGE(0), .ROW_W(12), .COL_W(8), .SEED(3))                 e3  (go[3],  d[3]);
    sdram_env #(.BL(2), .OPEN_PAGE(0), .DEPTH(2), .BA_W(1), .ROW_W(11), .COL_W(8), .SEED(4)) e4 (go[4], d[4]);
    sdram_env #(.DW(32), .CL(3), .DEPTH(1), .ROW_W(12), .COL_W(8), .SEED(5))            e5  (go[5],  d[5]);
    sdram_env #(.DW(8), .CLK_PS(7500), .CL(3), .BL(8), .OPEN_PAGE(0), .ADDR_MAP(1), .ROW_W(12), .SEED(6)) e6 (go[6], d[6]);
    sdram_env #(.CLK_PS(20000), .DEPTH(2), .REF_MAX(1), .ROW_W(12), .COL_W(8), .SEED(7)) e7 (go[7],  d[7]);
    sdram_env #(.CLK_PS(6000), .GRADE(1), .CL(3), .DEPTH(4), .REF_MAX(8), .ROW_W(12), .SEED(8)) e8 (go[8], d[8]);
    sdram_env #(.BL(1), .DEPTH(8), .ADDR_MAP(1), .ROW_W(12), .COL_W(8), .SEED(9))       e9  (go[9],  d[9]);
    sdram_env #(.CLK_PS(7500), .GRADE(2), .BL(2), .DEPTH(3), .ROW_W(12), .COL_W(10), .SEED(10)) e10 (go[10], d[10]);
    sdram_env #(.CLK_PS(6000), .GRADE(1), .CL(3), .BL(4), .OPEN_PAGE(0), .DW(32), .ROW_W(11), .COL_W(8), .SEED(11)) e11 (go[11], d[11]);
    sdram_env #(.CLK_PS(20000), .BL(1), .DEPTH(4), .BA_W(1), .ROW_W(11), .COL_W(8), .SEED(12)) e12 (go[12], d[12]);

    integer i, checks = 0, errors = 0;
    reg quick;
    task add(input integer c, input integer e); begin checks = checks + c;  errors = errors + e; end endtask
    initial begin
        quick = $test$plusargs("quick");
        if ($test$plusargs("wave")) begin $dumpfile("sim/sdram.vcd");  $dumpvars(0, demo); end
        for (i = 0; i <= N && !(quick && errors != 0); i = i + 1) begin
            #1 go[i] = 1;  wait (d[i]);
            case (i)
                0: begin add(mc.checks, mc.errors);
                         $display("[checker check] %0d checks with hand-made command sequences, %0d mistakes", mc.checks, mc.errors);
                         add(ru.checks, ru.errors);
                         $display("[refresh counter] %0d clocks, %0d of them with a refresh due and done at once, %0d errors",
                                  ru.checks, ru.same, ru.errors); end
                1: add(e1.checks, e1.errors);     2: add(e2.checks, e2.errors);
                3: add(e3.checks, e3.errors);     4: add(e4.checks, e4.errors);
                5: add(e5.checks, e5.errors);     6: add(e6.checks, e6.errors);
                7: add(e7.checks, e7.errors);     8: add(e8.checks, e8.errors);
                9: add(e9.checks, e9.errors);     10: add(e10.checks, e10.errors);
                11: add(e11.checks, e11.errors);  12: add(e12.checks, e12.errors);
            endcase
        end
        if (errors == 0) $display("\n*** ALL TESTS PASSED : %0d checks, 0 errors ***\n", checks);
        else             $display("\n*** TEST FAILED : %0d errors in %0d checks ***\n", errors, checks);
        $finish;
    end
    initial begin #200_000_000 $display("\n*** TEST FAILED : timeout ***\n");  $finish; end
    demo demo ();
endmodule

// Small demo for the waveform picture: a short power-up, then look-ahead at work
module demo;
    reg clk = 0;  initial if ($test$plusargs("wave")) repeat (200) #5 clk = ~clk;
    reg rst_n = 1, v = 0, we = 0, power = 0;  reg [22:0] addr = 0;  reg [31:0] wd = 0;
    wire ready, rv, idone, cke, cs_n, ras_n, cas_n, we_n, oe, qoe, dqm;
    wire [31:0] rdata;  wire [1:0] ba;  wire [12:0] a;  wire [7:0] dq_o, q;
    sdram_ctrl #(.DW(8), .COL_W(10), .INIT_PS(80000), .INIT_REF(2)) dut (.clk(clk), .rst_n(rst_n), .req_valid(v),
        .req_ready(ready), .req_we(we), .req_addr(addr), .req_wdata(wd), .req_wstrb(4'hF), .rsp_valid(rv),
        .rsp_rdata(rdata), .init_done(idone), .sd_cke(cke), .sd_cs_n(cs_n), .sd_ras_n(ras_n), .sd_cas_n(cas_n),
        .sd_we_n(we_n), .sd_ba(ba), .sd_a(a), .sd_dqm(dqm), .sd_dq_o(dq_o), .sd_dq_oe(oe), .sd_dq_i(q));
    wire #1.5 b_ras = ras_n, b_cas = cas_n, b_we = we_n, b_oe = oe, b_dqm = dqm;
    wire [1:0] #1.5 b_ba = ba;  wire [12:0] #1.5 b_a = a;  wire [7:0] #1.5 b_dq = dq_o;
    sdram_model #(.DW(8), .COL_W(10), .QUIET(1)) chip (.clk(clk), .cke(cke), .cs_n(1'b0), .ras_n(b_ras), .cas_n(b_cas),
        .we_n(b_we), .ba(b_ba), .a(b_a), .dqm(b_dqm), .dq_i(b_dq), .dq_i_oe(b_oe), .dq_o(q), .dq_o_oe(qoe),
        .power_on(power), .restart(1'b0));

    // for the picture only
    wire [7:0]  dq = b_oe ? b_dq : qoe ? q : 8'hzz;
    wire [31:0] answer = rv ? rdata : 32'hz;
    reg  [31:0] cmd_text;
    always @(*) case ({ras_n, cas_n, we_n})
        3: cmd_text = "ACT";  5: cmd_text = "RD";  4: cmd_text = "WR";  2: cmd_text = "PRE";
        1: cmd_text = "REF";  0: cmd_text = "LMR";  default: cmd_text = "";
    endcase

    task ask(input w, input [1:0] b, input [12:0] r, input [9:0] c, input [31:0] d); begin
        v <= 1;  we <= w;  addr <= {r, b, c[9:2]};  wd <= d;
        @(posedge clk);  while (!ready) @(posedge clk);  v <= 0;
    end endtask
    initial begin
        #2 rst_n = 0;  power = 1;  #20 rst_n = 1;
        wait (idone);  @(posedge clk);
        ask(1, 0, 1, 0, 32'hA3A2A1A0);              // bank 0, row 1
        ask(1, 1, 2, 0, 32'hB3B2B1B0);              // bank 1, row 2
        ask(0, 0, 1, 0, 0);                         // both back
        ask(0, 1, 2, 0, 0);
        ask(0, 0, 7, 0, 0);                         // bank 0 again, but another row
    end
endmodule
