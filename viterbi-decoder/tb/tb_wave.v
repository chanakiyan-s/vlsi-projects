// Short run for the waveform picture: a small decoder (K = 3, generators 7 and
// 5, register exchange, depth 8) receives one frame with one wrong bit.
`timescale 1ns/1ps
module tb_wave;
    reg clk = 0, rst_n = 0;
    always #5 clk = ~clk;

    localparam N = 14;                               // 12 data bits + 2 tail bits
    reg [0:N-1] data = 14'b1011_0010_1110_00;
    reg         s_valid = 0, s_last = 0;
    reg  [2:0]  s_a = 0, s_b = 0;
    reg         sent_bit = 0, hit = 0;
    wire        s_ready, m_valid, m_bit, m_last;

    viterbi_decoder #(.K(3), .GA(3'o7), .GB(3'o5), .SW(3), .D(8), .TRACE(0)) dut (
        .clk(clk), .rst_n(rst_n), .s_valid(s_valid), .s_ready(s_ready),
        .s_a(s_a), .s_b(s_b), .s_erase(2'b00), .s_last(s_last),
        .m_valid(m_valid), .m_ready(1'b1), .m_bit(m_bit), .m_last(m_last));

    // path metric of each state, as plain numbers (0 = best)
    localparam MW = 8;                               // same as dut.MW
    wire [1:0]    best = dut.best;
    wire [MW-1:0] low  = dut.pm[best*MW +: MW];
    wire [MW-1:0] pm0  = dut.pm[0*MW +: MW] - low;
    wire [MW-1:0] pm1  = dut.pm[1*MW +: MW] - low;
    wire [MW-1:0] pm2  = dut.pm[2*MW +: MW] - low;
    wire [MW-1:0] pm3  = dut.pm[3*MW +: MW] - low;

    integer t, i, bad;
    reg a, b, p1, p2;
    reg [0:11] out;
    initial begin
        $dumpfile("sim/wave.vcd");
        $dumpvars(0, tb_wave);
        repeat (2) @(posedge clk);
        #1 rst_n = 1;
        p1 = 0; p2 = 0;
        for (t = 0; t < N; t = t + 1) begin
            a = data[t] ^ p1 ^ p2;
            b = data[t] ^ p2;
            hit = (t == 5);                          // the channel flips A here
            s_valid = 1; s_last = (t == N-1); sent_bit = data[t];
            s_a = (a ^ hit) ? 3'd7 : 3'd0;
            s_b = b ? 3'd7 : 3'd0;
            p2 = p1; p1 = data[t];
            @(posedge clk); #1;
        end
        s_valid = 0; s_last = 0; hit = 0;
        repeat (16) @(posedge clk);
        $display("wave: %0s", (i == 12 && out == data[0:11]) ? "decoded data is right" : "WRONG");
        $finish;
    end
    initial i = 0;
    always @(posedge clk) if (m_valid) begin out[i] = m_bit; i = i + 1; end
endmodule
