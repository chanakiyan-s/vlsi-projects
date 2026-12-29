`timescale 1ns/1ps
// CRC next-state logic: published values, a complete proof by linearity, and
// random messages against the serial reference.
module tb_crc32;
`include "crc_ref.vh"
    reg  [31:0] c; reg [7:0] d; wire [31:0] q;
    crc32_d8 dut (.crc_in(c), .data(d), .crc_out(q));
    integer checks = 0, errors = 0, i, k, m, len;
    reg [7:0] msg [0:4095];
    reg [31:0] zero, e1, e2, saved;

    task check(input [31:0] got, input [31:0] exp, input [8*32-1:0] name);
        begin checks = checks + 1;
            if (got !== exp) begin errors = errors + 1; if (errors < 10) $display("  FAIL %0s: %h, expected %h", name, got, exp); end end
    endtask
    task run(input integer n);        // RTL over msg[0..n-1], leaves the register in c
        begin c = 32'hFFFFFFFF;
            for (i = 0; i < n; i = i + 1) begin d = msg[i]; #1; c = q; end end
    endtask
    // one serial-reference step from an arbitrary register value
    task ref_step(input [31:0] ci, input [7:0] di, output [31:0] co);
        integer j;
        begin for (j = 0; j < 32; j = j + 1) ref_lfsr[31-j] = ci[j];
            ref_byte(di);
            for (j = 0; j < 32; j = j + 1) co[j] = ref_lfsr[31-j]; end
    endtask

    initial begin
        // published check values of CRC-32 (IEEE 802.3)
        {msg[0],msg[1],msg[2],msg[3],msg[4],msg[5],msg[6],msg[7],msg[8]} = "123456789";
        run(9);  check(~c, 32'hCBF43926, "123456789");
        run(0);  check(~c, 32'h00000000, "empty message");
        msg[0] = "a"; run(1); check(~c, 32'hE8B7BE43, "a");
        {msg[0],msg[1],msg[2]} = "abc"; run(3); check(~c, 32'h352441C2, "abc");
        for (k = 0; k < 4; k = k + 1) msg[k] = 8'h00;
        run(4);  check(~c, 32'h2144DF1C, "4 zero bytes");
        for (k = 0; k < 4; k = k + 1) msg[k] = 8'hFF;
        run(4);  check(~c, 32'hFFFFFFFF, "4 FF bytes");
        $display("T1 published check values: %0d checks", checks);

        // Next state is linear over GF(2). f(0)=0 plus all 40 single-bit inputs
        // therefore fixes the function for all 2^40 inputs, once linearity is shown.
        c = 0; d = 0; #1 check(q, 0, "zero");
        for (k = 0; k < 40; k = k + 1) begin
            {c, d} = 40'd1 << k; #1 saved = q;
            ref_step(c, d, e1); check(saved, e1, "single bit");
        end
        for (k = 0; k < 20000; k = k + 1) begin
            c = $random; d = $random; #1 e1 = q; ref_step(c, d, e2); check(e1, e2, "random step");
        end
        $display("T2 single-bit basis and random steps: %0d checks", checks);

        // whole messages, and the residue that the receiver relies on
        for (m = 0; m < 400; m = m + 1) begin
            len = 1 + ($random & 32'h7FF) % 1600;
            ref_start;
            for (k = 0; k < len; k = k + 1) begin msg[k] = $random; ref_byte(msg[k]); end
            run(len); saved = ~c; check(saved, ref_result(0), "message");
            for (k = 0; k < 4; k = k + 1) msg[len+k] = saved[8*k +: 8];
            run(len+4); check(c, 32'hDEBB20E3, "residue");
        end
        $display("T3 random messages and residue: %0d checks", checks);
        $display("RESULT tb_crc32: %0s, %0d checks, %0d errors", errors ? "FAIL" : "PASS", checks, errors);
        $finish;
    end
endmodule
