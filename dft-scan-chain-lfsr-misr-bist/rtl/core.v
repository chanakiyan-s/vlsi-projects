// The mission logic: a small command-driven ALU with a 14-bit timer.
//
// This file knows nothing about test. Scan flip-flops, wrapper cells and test
// points are added later, on the synthesised netlist, by tools/scan_insert.py.
// That is also the order of work in a real flow.
//
//   op 0 LOAD  acc = data            op 4 OR
//   op 1 ADD   acc = acc + data      op 5 XOR
//   op 2 SUB   acc = acc - data      op 6 TIMER start, count from {data, 6'd0}
//   op 3 AND                         op 7 ADC   acc = acc + data + carry
//
// The timer is hard to test on purpose. "tc" is set only when all 14 timer
// bits are 1, which a random pattern does once in 16,384 tries.
module core (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        cmd_valid,
    input  wire [2:0]  cmd_op,
    input  wire [7:0]  cmd_data,
    input  wire        tmr_en,
    output reg  [7:0]  acc,
    output reg         carry,
    output reg         zero,
    output reg         ovf,
    output reg  [13:0] tmr,
    output wire        parity,
    output wire        irq
);
    // stage 1: register the command
    reg       v1;
    reg [2:0] op1;
    reg [7:0] d1;
    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin
            v1  <= 1'b0;
            op1 <= 3'd0;
            d1  <= 8'd0;
        end else begin
            v1 <= cmd_valid;
            if (cmd_valid) begin
                op1 <= cmd_op;
                d1  <= cmd_data;
            end
        end

    // stage 2: execute
    wire       is_sub  = (op1 == 3'd2);
    wire       is_adc  = (op1 == 3'd7);
    wire       is_tmr  = (op1 == 3'd6);
    wire       is_arith = (op1 == 3'd1) | is_sub | is_adc;
    wire [7:0] opb     = is_sub ? ~d1 : d1;
    wire       cin     = is_sub | (is_adc & carry);
    wire [8:0] sum     = {1'b0, acc} + {1'b0, opb} + {8'd0, cin};

    reg [7:0] res;
    always @* case (op1)
        3'd0:    res = d1;
        3'd3:    res = acc & d1;
        3'd4:    res = acc | d1;
        3'd5:    res = acc ^ d1;
        default: res = sum[7:0];
    endcase

    wire upd = v1 & ~is_tmr;
    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin
            acc   <= 8'd0;
            carry <= 1'b0;
            zero  <= 1'b0;
            ovf   <= 1'b0;
        end else if (upd) begin
            acc  <= res;
            zero <= (res == 8'd0);
            if (is_arith) begin
                carry <= sum[8];
                ovf   <= (acc[7] == opb[7]) & (sum[7] != acc[7]);
            end
        end

    // timer. The carry is split into two halves; "half" is kept as a named net
    // so that the scan insertion tool can put a test point on it.
    reg run, tc;
    (* keep *) wire half;
    assign half = run & tmr_en & (&tmr[6:0]);
    wire last = half & (&tmr[13:7]);
    wire tst  = v1 & is_tmr;

    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin
            tmr <= 14'd0;
            run <= 1'b0;
            tc  <= 1'b0;
        end else if (tst) begin
            tmr <= {d1, 6'd0};
            run <= 1'b1;
            tc  <= 1'b0;
        end else begin
            if (run & tmr_en) tmr[6:0]  <= tmr[6:0] + 7'd1;
            if (half)         tmr[13:7] <= tmr[13:7] + 7'd1;
            if (last) begin
                tc  <= 1'b1;
                run <= 1'b0;
            end
        end

    assign parity = ^acc;
    assign irq    = tc & tmr_en;
endmodule
