// The only module of the testbench: clock, DUT, interface, and the call that
// starts the class world.
module tb_top;
    import mini_uvm_pkg::*;
    import fifo_env_pkg::*;

    parameter DW = 8, DEPTH = 16, AF_LEVEL = 14, AE_LEVEL = 2, FWFT = 0;
    localparam CW = $clog2(DEPTH + 1);

    logic clk = 0;
    always #5 clk = ~clk;                  // 100 MHz

    logic          rst_n, flush, wr_en, rd_en;
    logic [DW-1:0] wdata;
    wire  [DW-1:0] rdata;
    wire           rvalid, full, empty, almost_full, almost_empty, overflow, underflow;
    wire  [CW-1:0] count;

    sync_fifo #(.DW(DW), .DEPTH(DEPTH), .AF_LEVEL(AF_LEVEL), .AE_LEVEL(AE_LEVEL), .FWFT(FWFT)) dut (.*);

    fifo_if vif (.clk, .rst_n, .flush, .wr_en, .rd_en, .wdata(32'(wdata)), .rdata(32'(rdata)),
                 .rvalid, .full, .empty, .almost_full, .almost_empty, .overflow, .underflow,
                 .count(16'(count)));

    // Driver values reach the pins at the falling edge (see fifo_if.sv).
    always @(negedge clk) begin
        rst_n <= vif.rst_n_drv;
        flush <= vif.flush_drv;
        wr_en <= vif.wr_en_drv;
        rd_en <= vif.rd_en_drv;
        wdata <= vif.wdata_drv[DW-1:0];
    end

    initial begin
        fifo_cfg cfg;
        string   test;
        int      v;
        cfg          = new("cfg");
        cfg.vif      = vif;
        cfg.depth    = DEPTH;
        cfg.dw       = DW;
        cfg.af_level = AF_LEVEL;
        cfg.ae_level = AE_LEVEL;
        cfg.fwft     = (FWFT != 0);
        if ($value$plusargs("N=%d", v))         cfg.n_items = v;
        if ($value$plusargs("VERBOSITY=%d", v)) mu_report::verbosity = v;
        if (!$value$plusargs("COVFILE=%s", cfg.cov_file)) cfg.cov_file = "";
        if (!$value$plusargs("TEST=%s", test))  test = "smoke_test";
        if ($test$plusargs("SILENT"))           mu_report::silent = 1;
        if ($test$plusargs("WAVE")) begin
            $dumpfile("sim/tb_top.vcd");
            $dumpvars(0, tb_top);
        end
        mu_config_db #(fifo_cfg)::set(null, "test", "cfg", cfg);
        if (!$value$plusargs("TIMEOUT_US=%d", v)) v = 50_000;   // watchdog
        mu_root::run_test(test, 64'(v) * 1000);
        $finish;
    end

`ifdef CODECOV                             // set by tools/code_coverage.sh only
    final $c("Verilated::threadContextp()->coveragep()->write(\"build/codecov.dat\");");
`endif
endmodule
