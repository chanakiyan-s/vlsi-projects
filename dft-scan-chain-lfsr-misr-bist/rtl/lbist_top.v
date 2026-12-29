// The core with three ways to use it:
//   functional : test_mode = 0 and no BIST running
//   ATE scan   : test_mode = 1, the tester drives scan_en and scan_in
//   logic BIST : pulse bist_start, wait for bist_done, read bist_pass
module lbist_top #(
    parameter        CHAINS = 4,
    parameter        LEN    = 14,
    parameter [23:0] SEED   = 24'hACE1B7
) (
    input  wire        clk,
    input  wire        rst_n,
    // functional pins
    input  wire        cmd_valid,
    input  wire [2:0]  cmd_op,
    input  wire [7:0]  cmd_data,
    input  wire        tmr_en,
    output wire [7:0]  acc,
    output wire        carry,
    output wire        zero,
    output wire        ovf,
    output wire [13:0] tmr,
    output wire        parity,
    output wire        irq,
    // tester pins
    input  wire              test_mode,
    input  wire              scan_en,
    input  wire [CHAINS-1:0] scan_in,
    output wire [CHAINS-1:0] scan_out,
    // BIST. For diagnosis, run it with a smaller bist_npat and read the signature.
    input  wire        bist_start,
    input  wire [15:0] bist_npat,
    input  wire [15:0] bist_golden,
    output wire        bist_busy,
    output wire        bist_done,
    output wire        bist_pass,
    output wire [15:0] bist_sig
);
    wire init, shift, compact, core_rst_n;
    wire [23:0]       prpg;
    wire [CHAINS-1:0] prpg_in, si, so;

    bist_ctrl #(.LEN(LEN)) u_ctrl (
        .clk(clk), .rst_n(rst_n), .start(bist_start & ~test_mode), .npat(bist_npat),
        .sig_match(bist_sig == bist_golden),
        .init(init), .shift(shift), .compact(compact),
        .busy(bist_busy), .done(bist_done), .pass(bist_pass), .core_rst_n(core_rst_n));

    lfsr #(.W(24)) u_prpg (
        .clk(clk), .rst_n(rst_n), .load(init), .seed(SEED), .en(shift), .q(prpg));
    phase_shifter u_ps (.state(prpg), .chain_in(prpg_in));

    misr #(.W(16), .N(CHAINS)) u_misr (
        .clk(clk), .rst_n(rst_n), .clr(init), .en(compact), .d(so), .sig(bist_sig));

    // BIST owns the scan pins while it runs
    assign si       = bist_busy ? prpg_in : scan_in;
    assign scan_out = bist_busy ? {CHAINS{1'b0}} : so;

    wire [7:0]  c_acc;
    wire [13:0] c_tmr;
    wire        c_carry, c_zero, c_ovf, c_parity, c_irq;
    core_scan u_core (
        .clk(clk), .rst_n(rst_n & core_rst_n),
        .cmd_valid(cmd_valid), .cmd_op(cmd_op), .cmd_data(cmd_data), .tmr_en(tmr_en),
        .acc(c_acc), .carry(c_carry), .zero(c_zero), .ovf(c_ovf), .tmr(c_tmr),
        .parity(c_parity), .irq(c_irq),
        .test_mode(test_mode | bist_busy), .pin_block(bist_busy),
        .scan_en(bist_busy ? shift : (scan_en & test_mode)),
        .scan_in(si), .scan_out(so));

    // During BIST the core outputs are noise. Keep them away from the chip.
    wire on = ~bist_busy;
    assign acc    = c_acc & {8{on}};
    assign tmr    = c_tmr & {14{on}};
    assign carry  = c_carry & on;
    assign zero   = c_zero & on;
    assign ovf    = c_ovf & on;
    assign parity = c_parity & on;
    assign irq    = c_irq & on;
endmodule
