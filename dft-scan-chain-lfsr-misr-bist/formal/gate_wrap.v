// The scan netlist in functional mode. The scan inputs stay free: with
// scan_en = 0 they must not matter.
module gate_wrap (
    input  wire        clk, rst_n, cmd_valid, tmr_en,
    input  wire [2:0]  cmd_op,
    input  wire [7:0]  cmd_data,
    output wire [7:0]  acc,
    output wire        carry, zero, ovf, parity, irq,
    output wire [13:0] tmr,
    input  wire [3:0]  scan_in
);
    wire [3:0] so;
    core_scan u (.clk(clk), .rst_n(rst_n), .cmd_valid(cmd_valid), .cmd_op(cmd_op), .cmd_data(cmd_data),
        .tmr_en(tmr_en), .acc(acc), .carry(carry), .zero(zero), .ovf(ovf), .tmr(tmr), .parity(parity), .irq(irq),
        .test_mode(1'b0), .pin_block(1'b0), .scan_en(1'b0), .scan_in(scan_in), .scan_out(so));
endmodule
