`timescale 1ns/1ps
// Replays an input trace found by the formal tool on the infected core and compares it
// with the reference model. This shows that a formal counterexample is a real attack.
// Trace line: rst_n in_valid out_ready key plaintext (one line per clock)
module tb_replay;
    parameter TROJAN = 1;
    reg clk = 0, rst_n = 0, iv = 0, ordy = 0; reg [79:0] key = 0; reg [63:0] pt = 0;
    wire irdy, ov; wire [63:0] ct;
    always #5 clk = ~clk;
    present80_infected #(.TROJAN(TROJAN)) dut (.clk(clk), .rst_n(rst_n), .in_valid(iv), .in_ready(irdy), .in_key(key), .in_pt(pt),
        .out_valid(ov), .out_ready(ordy), .out_ct(ct));
    stream_model #(31, 1) m (clk, rst_n, 1'b1, iv, irdy, key, pt, ov, ordy, ct);
    integer f, n = 0; reg [1023:0] name;
    always @(posedge clk) if (rst_n && iv && irdy) $display("    block in: key %h plaintext %h", key, pt);
    initial begin
        if (!$value$plusargs("trace=%s", name)) $finish;
        f = $fopen(name, "r"); repeat (2) @(posedge clk); #1;
        while ($fscanf(f, "%b %b %b %h %h\n", rst_n, iv, ordy, key, pt) == 5) begin @(posedge clk) #1; n = n + 1; end
        iv = 0; ordy = 1; repeat (100) @(posedge clk);
        $display("REPLAY trojan %0d: %0d trace clocks, %0d clocks with a wrong output", TROJAN, n, m.errors);
        $finish;
    end
endmodule
