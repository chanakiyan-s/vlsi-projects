`timescale 1ns/1ps
// =============================================================================
// Self-checking UART testbench
//  T1  8N1 loopback, 300 random bytes through both FIFOs (scoreboard)
//  T2  8E1 loopback, 100 bytes        T3  8O2 loopback, 100 bytes
//  T4  framing-error detection        T5  parity-error detection
//  T6  baud tolerance: TB transmitter +3% / -3% off nominal bit time
//  T7  glitch rejection: 1/4-bit low pulse must not create a byte
// =============================================================================
module tb_uart_top;
    localparam CLK_FREQ = 50_000_000, BAUD = 1_000_000;
    localparam real BIT_NS = 1.0e9 / BAUD;

    reg clk = 0, rst_n = 0;
    reg parity_en = 0, parity_odd = 0, two_stop = 0;
    reg [7:0] tx_data = 0; reg tx_wr = 0, rx_rd = 0;
    wire [7:0] rx_data; wire tx_full, rx_empty, parity_err, frame_err, rx_overrun, txd;
    reg loop = 1, tb_rxd = 1;
    wire rxd = loop ? txd : tb_rxd;

    uart_top #(.CLK_FREQ(CLK_FREQ), .BAUD(BAUD), .FIFO_DEPTH(16)) dut (
        .clk(clk), .rst_n(rst_n), .parity_en(parity_en), .parity_odd(parity_odd), .two_stop(two_stop),
        .tx_data(tx_data), .tx_wr(tx_wr), .tx_full(tx_full),
        .rx_data(rx_data), .rx_rd(rx_rd), .rx_empty(rx_empty),
        .parity_err(parity_err), .frame_err(frame_err), .rx_overrun(rx_overrun),
        .txd(txd), .rxd(rxd));

    always #10 clk = ~clk;   // 50 MHz

    integer errors = 0, checked = 0;
    reg [7:0] sb [0:1023];    // scoreboard queue
    integer wp = 0, rp = 0;

    task reset_dut; begin
        rst_n = 0; repeat (5) @(posedge clk); rst_n = 1; repeat (5) @(posedge clk);
        wp = 0; rp = 0;
    end endtask

    // ---- RX consumer (runs forever, compares against scoreboard) ----
    always @(posedge clk) begin
        if (loop) rx_rd <= 1'b0;
        if (rst_n && loop && !rx_empty && !rx_rd) begin
            rx_rd <= 1'b1;
            if (loop) begin
                if (rp >= wp || rx_data !== sb[rp]) begin
                    errors = errors + 1;
                    $display("  [ERR] rx %02h expected %02h", rx_data, sb[rp]);
                end
                rp = rp + 1; checked = checked + 1;
            end
        end
    end

    task send_bytes(input integer n);
        integer k;
        begin
            for (k = 0; k < n; k = k + 1) begin
                @(negedge clk);
                while (tx_full) @(negedge clk);
                tx_data = $random; tx_wr = 1;
                sb[wp % 1024] = tx_data; wp = wp + 1;
                @(negedge clk) tx_wr = 0;
            end
            wait (rp == wp);
            repeat (100) @(posedge clk);
        end
    endtask

    // TB-side serial driver with adjustable bit time
    task drive_frame(input [7:0] b, input par_bit, input use_par, input stop_val, input real bit_ns);
        integer k;
        begin
            tb_rxd = 0; #(bit_ns);
            for (k = 0; k < 8; k = k + 1) begin tb_rxd = b[k]; #(bit_ns); end
            if (use_par) begin tb_rxd = par_bit; #(bit_ns); end
            tb_rxd = stop_val; #(bit_ns);
            tb_rxd = 1; #(bit_ns);
        end
    endtask

    integer k, got_before;
    reg [7:0] rb;
    initial begin
        $dumpfile("sim/uart.vcd");
        $dumpvars(0, tb_uart_top);

        // ---------------- T1: 8N1 loopback ----------------
        reset_dut; send_bytes(300);
        $display("[T1] 8N1 loopback   : %0d bytes checked", checked);

        // ---------------- T2: 8E1 ----------------
        parity_en = 1; parity_odd = 0; reset_dut; send_bytes(100);
        $display("[T2] 8E1 loopback   : %0d bytes checked total", checked);

        // ---------------- T3: 8O2 ----------------
        parity_odd = 1; two_stop = 1; reset_dut; send_bytes(100);
        $display("[T3] 8O2 loopback   : %0d bytes checked total", checked);
        if (parity_err || frame_err || rx_overrun) begin errors = errors + 1; $display("  [ERR] unexpected error flag"); end

        // ---------------- T4: framing error ----------------
        loop = 0; parity_en = 0; two_stop = 0; reset_dut;
        drive_frame(8'hA5, 0, 0, 1'b0, BIT_NS);
        repeat (200) @(posedge clk);
        if (!frame_err) begin errors = errors + 1; $display("  [ERR] framing error not detected"); end
        else $display("[T4] framing error detected");

        // ---------------- T5: parity error ----------------
        parity_en = 1; parity_odd = 0; reset_dut;
        drive_frame(8'h07, 1'b0, 1, 1'b1, BIT_NS);   // 0x07 has odd #1s -> even parity bit must be 1
        repeat (200) @(posedge clk);
        if (!parity_err || frame_err) begin errors = errors + 1; $display("  [ERR] parity error not detected"); end
        else $display("[T5] parity error detected");

        // ---------------- T6: baud tolerance +/-3% ----------------
        parity_en = 0; reset_dut;
        for (k = 0; k < 40; k = k + 1) begin
            rb = $random;
            drive_frame(rb, 0, 0, 1'b1, (k < 20) ? BIT_NS * 1.03 : BIT_NS * 0.97);
            repeat (5) @(posedge clk);
            if (rx_empty || rx_data !== rb) begin
                errors = errors + 1; $display("  [ERR] tolerance byte %0d: got %02h exp %02h", k, rx_data, rb);
            end
            @(negedge clk) rx_rd = 1; @(negedge clk) rx_rd = 0;
        end
        if (frame_err) begin errors = errors + 1; $display("  [ERR] frame error during tolerance test"); end
        $display("[T6] +/-3%% baud tolerance: 40 bytes checked");

        // ---------------- T7: glitch rejection ----------------
        reset_dut;
        tb_rxd = 0; #(BIT_NS/4); tb_rxd = 1; #(BIT_NS * 12);
        if (!rx_empty) begin errors = errors + 1; $display("  [ERR] glitch produced a byte"); end
        else $display("[T7] 1/4-bit glitch rejected");

        if (errors == 0) $display("\n*** TEST PASSED : all 7 UART tests, %0d loopback bytes + 40 tolerance bytes, 0 errors ***\n", checked);
        else             $display("\n*** TEST FAILED : %0d errors ***\n", errors);
        $finish;
    end
endmodule
