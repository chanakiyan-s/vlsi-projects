// Low-power 2-stage ALU with valid/ready handshakes.
//   stage 1: operand registers     stage 2: result and flag registers
// The three parameters switch the power-saving techniques on one by one. The
// results and the timing stay the same, so the variants can be compared:
//   GATE  0 enable muxes, clock always on       1 clock gating
//   ISO   0 shared operands reach every unit    1 AND gates block unused units
//         2 each unit has its own operand registers, loaded only for its ops
//   PG    1 the multiplier is switched off when idle (needs GATE = 1, ISO = 2)
// op[3:2] picks the unit: 0 add, 1 logic, 2 shift, 3 multiply.
module lp_alu #(
    parameter W    = 32,            // power of two
    parameter GATE = 1,
    parameter ISO  = 2,
    parameter PG   = 1,
    parameter IDLE = 16
) (
    input  wire         clk, rst_n,
    input  wire         scan_en,    // scan shift: all gated clocks run
    input  wire         in_valid,
    output wire         in_ready,
    input  wire [3:0]   op,
    input  wire [W-1:0] a, b,
    output wire         out_valid,
    input  wire         out_ready,
    output wire [W-1:0] result,
    output wire [3:0]   flags,      // {N, Z, C, V}
    // multiplier power switch
    input  wire         sleep_en,
    output wire         mul_pwr_en,
    input  wire         mul_pwr_ack
);
    localparam SW    = $clog2(W);
    localparam PG_ON = (PG != 0) && (GATE != 0) && (ISO == 2);
    localparam BW    = 2*W + 2;     // one operand bank: op, a, b

    // ------------------------------------------------ pipeline control
    // A handful of flops: too few to pay for an ICG, so they are not gated.
    reg        v1, v2;
    reg  [1:0] unit;                            // unit of the op in stage 1
    wire       mul_ready;
    wire       s2_free = !v2 || out_ready;
    wire       s1_free = !v1 || s2_free;
    wire       s1_go   = v1 && s2_free;
    wire       load    = in_valid && in_ready;
    assign in_ready  = s1_free && (op[3:2] != 2'd3 || mul_ready);
    assign out_valid = v2;
    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin
            v1 <= 1'b0; v2 <= 1'b0; unit <= 2'd0;
        end else begin
            if (s1_free) v1 <= load;
            if (s2_free) v2 <= v1;
            if (load)    unit <= op[3:2];
        end
    wire [3:0] sel = 4'b0001 << unit;           // one-hot, stage 1
    wire [3:0] ld  = {4{load}} & (4'b0001 << op[3:2]);

    // ------------------------------------------------ operands of each unit
    wire [BW-1:0] x0, x1, x2;                   // {op[1:0], a, b}
    wire [W-1:0]  y0, y1, y2, y3;
    wire          c0, vf0;
    wire [BW-1:0] din = {op[1:0], a, b};
    generate
        if (ISO == 2) begin : g_bank
            en_reg #(.W(BW), .GATE(GATE)) u_r0 (.clk(clk), .en(ld[0]), .test_en(scan_en), .d(din), .q(x0));
            en_reg #(.W(BW), .GATE(GATE)) u_r1 (.clk(clk), .en(ld[1]), .test_en(scan_en), .d(din), .q(x1));
            en_reg #(.W(BW), .GATE(GATE)) u_r2 (.clk(clk), .en(ld[2]), .test_en(scan_en), .d(din), .q(x2));
        end else begin : g_shared
            wire [BW-1:0] x;
            en_reg #(.W(BW), .GATE(GATE)) u_r (.clk(clk), .en(load), .test_en(scan_en), .d(din), .q(x));
            wire unused_ld = &{1'b0, ld};
            assign x0 = (ISO == 1) ? x & {BW{sel[0]}} : x;
            assign x1 = (ISO == 1) ? x & {BW{sel[1]}} : x;
            assign x2 = (ISO == 1) ? x & {BW{sel[2]}} : x;
        end
    endgenerate

    alu_add   #(.W(W)) u_add   (.op(x0[BW-1:2*W]), .a(x0[2*W-1:W]), .b(x0[W-1:0]),  .y(y0), .c(c0), .v(vf0));
    alu_logic #(.W(W)) u_logic (.op(x1[BW-1:2*W]), .a(x1[2*W-1:W]), .b(x1[W-1:0]),  .y(y1));
    alu_shift #(.W(W)) u_shift (.op(x2[BW-1:2*W]), .a(x2[2*W-1:W]), .sh(x2[SW-1:0]), .y(y2));
    wire unused = &{1'b0, x2[W-1:SW]};

    // ------------------------------------------------ multiplier
    generate
        if (PG_ON) begin : g_pg
            wire         gclk, iso;
            wire [W-1:0] y_raw;
            mul_pwr_ctrl #(.IDLE(IDLE)) u_pwr (
                .clk(clk), .rst_n(rst_n), .sleep_en(sleep_en),
                .req(in_valid && op[3:2] == 2'd3), .busy(v1 && unit == 2'd3),
                .pwr_ack(mul_pwr_ack), .pwr_en(mul_pwr_en), .iso(iso), .ready(mul_ready));
            icg u_icg (.clk(clk), .en(ld[3]), .test_en(scan_en), .gclk(gclk));
            mul_island #(.W(W)) u_isl (.gclk(gclk), .d_op(op[1:0]), .d_a(a), .d_b(b), .y(y_raw));
            assign y3 = y_raw & {W{~iso}};      // isolation cells, always-on
        end else begin : g_nopg
            wire [BW-1:0] x3;
            if (ISO == 2) begin : g_r
                en_reg #(.W(BW), .GATE(GATE)) u_r3 (.clk(clk), .en(ld[3]), .test_en(scan_en), .d(din), .q(x3));
            end else begin : g_s
                assign x3 = (ISO == 1) ? g_shared.x & {BW{sel[3]}} : g_shared.x;
            end
            alu_mul #(.W(W)) u_mul (.op(x3[BW-1:2*W]), .a(x3[2*W-1:W]), .b(x3[W-1:0]), .y(y3));
            assign mul_ready  = 1'b1;
            assign mul_pwr_en = 1'b1;
            wire unused_pg = &{1'b0, sleep_en, mul_pwr_ack};
        end
    endgenerate

    // ------------------------------------------------ result
    wire [W-1:0] y = ({W{sel[0]}} & y0) | ({W{sel[1]}} & y1)
                   | ({W{sel[2]}} & y2) | ({W{sel[3]}} & y3);
    wire [3:0]   f = {y[W-1], y == {W{1'b0}}, sel[0] & c0, sel[0] & vf0};
    en_reg #(.W(W+4), .GATE(GATE)) u_res (.clk(clk), .en(s1_go), .test_en(scan_en),
                                          .d({f, y}), .q({flags, result}));
endmodule
