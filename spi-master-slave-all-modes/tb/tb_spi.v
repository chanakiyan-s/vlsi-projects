`timescale 1ns/1ps
// =============================================================================
// Self-checking SPI testbench. The master and slave are each checked against an
// independent model, so a matching bug in both cannot hide.
//  T1  RTL master  <-> RTL slave   : 4 modes x 3 clock dividers, random words
//  T2  RTL master  <-> model slave : model works on the real SCLK edges
//  T3  model master (asynchronous) <-> RTL slave
//  T4  bursts: chip select stays low, exactly 2*DW edges per word
//  T5  aborted word: slave drops the partial word and recovers
//  T6  chip-select decode: only the chosen line goes low
// Always on: SCLK never toggles while no chip select is active.
// =============================================================================
module tb_spi;
    localparam DW = 8, NSS = 4;
    reg clk = 0, rst_n = 0, cpol = 0, cpha = 0;
    reg [7:0] clk_div = 3;
    reg [1:0] ss_sel = 0;
    reg m_start = 0, m_burst = 0;
    reg  [DW-1:0] m_tx = 0, s_tx = 0;
    wire [DW-1:0] m_rx, s_rx;
    wire m_ready, m_rx_valid, s_rx_valid, m_sclk, m_mosi, s_miso, s_miso_oe;
    wire [NSS-1:0] m_cs_n;

    // wiring selection
    reg use_model_slave = 0, use_model_master = 0;
    reg mm_sclk = 0, mm_cs_n = 1, mm_mosi = 0;      // model master pins
    reg ms_miso = 0;                                // model slave pin
    wire s_sclk = use_model_master ? mm_sclk : m_sclk;
    wire s_cs_n = use_model_master ? mm_cs_n : (use_model_slave ? 1'b1 : m_cs_n[0]);
    wire s_mosi = use_model_master ? mm_mosi : m_mosi;
    wire m_miso = use_model_slave ? ms_miso : (s_miso_oe & s_miso);

    spi_top #(.DW(DW), .NSS(NSS)) dut (
        .clk(clk), .rst_n(rst_n), .cpol(cpol), .cpha(cpha), .clk_div(clk_div), .ss_sel(ss_sel),
        .m_start(m_start), .m_burst(m_burst), .m_tx_data(m_tx), .m_ready(m_ready),
        .m_rx_data(m_rx), .m_rx_valid(m_rx_valid), .m_sclk(m_sclk), .m_mosi(m_mosi),
        .m_miso(m_miso), .m_cs_n(m_cs_n),
        .s_tx_data(s_tx), .s_rx_data(s_rx), .s_rx_valid(s_rx_valid), .s_sclk(s_sclk),
        .s_cs_n(s_cs_n), .s_mosi(s_mosi), .s_miso(s_miso), .s_miso_oe(s_miso_oe));

    always #5 clk = ~clk;

    integer errors = 0, words = 0, edges = 0, s_count = 0, cs_falls = 0;
    task check(input [DW-1:0] got, input [DW-1:0] exp, input [8*20-1:0] what);
        begin
            words = words + 1;
            if (got !== exp) begin
                errors = errors + 1;
                $display("  [ERR] %0s mode %0d%0d div %0d: got %02h expected %02h", what, cpol, cpha, clk_div, got, exp);
            end
        end
    endtask

    // ---------------- always-on monitors ----------------
    reg mon = 0;
    always @(m_sclk) if (mon) begin
        edges = edges + 1;
        if (&m_cs_n) begin errors = errors + 1; $display("  [ERR] SCLK toggled with no chip select, t=%0t", $time); end
    end
    always @(negedge m_cs_n[0]) cs_falls = cs_falls + 1;
    reg [DW-1:0] s_last;
    always @(posedge clk) if (s_rx_valid) begin s_last <= s_rx; s_count = s_count + 1; end

    // ---------------- behavioural slave: works on real pins ----------------
    reg [DW-1:0] ms_tx = 0, ms_rx = 0;
    integer ms_i = 0;
    always @(negedge m_cs_n[0]) begin ms_i = 0; if (!cpha) ms_miso = ms_tx[DW-1]; end
    always @(m_sclk) if (use_model_slave && !m_cs_n[0]) begin
        if ((m_sclk != cpol) ^ cpha) begin           // sampling edge
            ms_rx = {ms_rx[DW-2:0], m_mosi}; ms_i = ms_i + 1;
        end else begin                               // data-change edge
            #7 ms_miso = (ms_i < DW) ? ms_tx[DW-1-ms_i] : 1'b0;
        end
    end

    task do_reset; begin
        mon = 0; rst_n = 0; repeat (4) @(negedge clk); rst_n = 1; repeat (6) @(negedge clk);
        edges = 0; mon = 1;
    end endtask

    task master_word(input [DW-1:0] d, input b, output [DW-1:0] r);
        begin
            @(negedge clk); while (!m_ready) @(negedge clk);
            m_tx = d; m_burst = b; m_start = 1;
            @(negedge clk) m_start = 0;
            while (!m_rx_valid) @(negedge clk);
            r = m_rx;
        end
    endtask

    // ---------------- behavioural master, not aligned to clk ----------------
    task model_master_word(input [DW-1:0] d, input real half, input integer nbits, output [DW-1:0] r);
        integer k;
        begin
            r = 0;
            for (k = 0; k < nbits; k = k + 1) begin
                if (!cpha) begin
                    mm_mosi = d[DW-1-k]; #(half);
                    mm_sclk = ~cpol; r = {r[DW-2:0], s_miso}; #(half);
                    mm_sclk = cpol;
                end else begin
                    #(half); mm_sclk = ~cpol; mm_mosi = d[DW-1-k];
                    #(half); mm_sclk = cpol; r = {r[DW-2:0], s_miso};
                end
            end
        end
    endtask

    integer mode, dv, n, e0, c0, cnt0;
    reg [DW-1:0] a, b, r;
    initial begin
        $dumpfile("sim/spi.vcd"); $dumpvars(0, tb_spi);

        // ---------------- T1 ----------------
        for (mode = 0; mode < 4; mode = mode + 1)
            for (dv = 0; dv < 3; dv = dv + 1) begin
                {cpol, cpha} = mode[1:0];
                clk_div = (dv == 0) ? 8'd3 : (dv == 1) ? 8'd4 : 8'd11;
                do_reset;
                for (n = 0; n < 50; n = n + 1) begin
                    a = (n == 0) ? 8'h00 : (n == 1) ? 8'hFF : (n == 2) ? 8'h80 : (n == 3) ? 8'h01 : $random;
                    b = (n == 0) ? 8'hFF : (n == 1) ? 8'h00 : (n == 2) ? 8'h01 : (n == 3) ? 8'h80 : $random;
                    s_tx = b; repeat (2) @(negedge clk);
                    master_word(a, 0, r);
                    check(r, b, "T1 master rx");
                    wait (m_ready); repeat (4) @(negedge clk);
                    check(s_last, a, "T1 slave rx");
                end
                if (edges != 50*2*DW) begin errors = errors + 1; $display("  [ERR] T1 edge count %0d", edges); end
            end
        $display("[T1] RTL master <-> RTL slave   : %0d words checked", words);

        // ---------------- T2 ----------------
        n = words; use_model_slave = 1;
        for (mode = 0; mode < 4; mode = mode + 1) begin
            {cpol, cpha} = mode[1:0]; clk_div = 8'd1; do_reset;
            for (dv = 0; dv < 50; dv = dv + 1) begin
                a = $random; ms_tx = $random;
                master_word(a, 0, r);
                check(r, ms_tx, "T2 master rx"); check(ms_rx, a, "T2 model rx");
                wait (m_ready);
            end
        end
        use_model_slave = 0;
        $display("[T2] RTL master <-> model slave : %0d words checked", words - n);

        // ---------------- T3 ----------------
        n = words; use_model_master = 1;
        for (mode = 0; mode < 4; mode = mode + 1) begin
            {cpol, cpha} = mode[1:0]; mm_sclk = cpol; do_reset;
            for (dv = 0; dv < 50; dv = dv + 1) begin
                a = $random; b = $random; s_tx = b; #(13.7);
                mm_cs_n = 0; #(61.3);
                model_master_word(a, 61.3, DW, r);
                #(61.3) mm_cs_n = 1; #(97.1);
                check(r, b, "T3 model rx"); check(s_last, a, "T3 slave rx");
            end
        end
        $display("[T3] async model master <-> RTL slave : %0d words checked", words - n);

        // ---------------- T5 (needs the model master) ----------------
        for (mode = 0; mode < 4; mode = mode + 1) begin
            {cpol, cpha} = mode[1:0]; mm_sclk = cpol; do_reset;
            cnt0 = s_count;
            mm_cs_n = 0; #(61.3); model_master_word(8'hFF, 61.3, 5, r); #(61.3) mm_cs_n = 1; #(97.1);
            if (s_count != cnt0) begin errors = errors + 1; $display("  [ERR] T5 partial word was reported"); end
            s_tx = 8'h3C; #20 mm_cs_n = 0; #(61.3); model_master_word(8'hA6, 61.3, DW, r); #(61.3) mm_cs_n = 1; #(97.1);
            check(r, 8'h3C, "T5 model rx"); check(s_last, 8'hA6, "T5 slave rx");
        end
        use_model_master = 0; mm_sclk = 0;
        $display("[T5] aborted word dropped, next word correct in all modes");

        // ---------------- T4 ----------------
        n = words;
        for (mode = 0; mode < 4; mode = mode + 1) begin
            {cpol, cpha} = mode[1:0]; clk_div = 8'd5; do_reset;
            s_tx = 8'h10; repeat (3) @(negedge clk);
            e0 = edges; c0 = cs_falls;
            for (dv = 0; dv < 16; dv = dv + 1) begin
                a = $random;
                fork
                    master_word(a, dv != 15, r);
                    // host reloads the slave straight after it reports a word
                    begin @(posedge s_rx_valid); b = s_tx; @(negedge clk) s_tx = s_tx + 8'h11; end
                join
                check(r, b, "T4 master rx"); check(s_rx, a, "T4 slave rx");
            end
            wait (m_ready);
            if (edges - e0 != 16*2*DW) begin errors = errors + 1; $display("  [ERR] T4 edges %0d", edges - e0); end
            if (cs_falls - c0 != 1) begin errors = errors + 1; $display("  [ERR] T4 chip select pulsed %0d times", cs_falls - c0); end
        end
        $display("[T4] 16-word bursts under one chip select : %0d words checked", words - n);

        // ---------------- T6 ----------------
        for (dv = 0; dv < NSS; dv = dv + 1) begin
            ss_sel = dv[1:0];
            @(negedge clk) m_start = 1; m_burst = 0; @(negedge clk) m_start = 0;
            repeat (5) @(negedge clk);
            if (m_cs_n !== ~(4'b0001 << dv)) begin errors = errors + 1; $display("  [ERR] T6 cs_n = %b", m_cs_n); end
            wait (m_ready);
        end
        $display("[T6] chip-select decode checked");

        if (errors == 0) $display("\n*** TEST PASSED : 6 SPI tests, %0d word checks, 0 errors ***\n", words);
        else             $display("\n*** TEST FAILED : %0d errors ***\n", errors);
        $finish;
    end
    initial begin #20_000_000 $display("*** TEST FAILED : TIMEOUT ***"); $finish; end
endmodule
