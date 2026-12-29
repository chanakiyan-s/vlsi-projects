`timescale 1ns/1ps
// =============================================================================
// Iterative CORDIC: one rotation unit used N times
// -----------------------------------------------------------------------------
// Same latency as the pipeline (N+2 clocks), but a new angle only every N+1.
// step = 0       idle
// step = 1 to N  rotation number step
// step = N+1     round and move to the output register
// The output register is separate, so the next angle can enter in the same clock
// as the rounding step, and can be worked on while a result waits to be taken.
// =============================================================================
module cordic_iter #(
    parameter W  = 16,
    parameter PW = 16,
    parameter N  = 16,
    parameter G  = 6
)(
    input  wire                clk,
    input  wire                rst_n,       // asynchronous, active low
    input  wire                in_valid,
    output wire                in_ready,
    input  wire [PW-1:0]       phase,
    output reg                 out_valid,
    input  wire                out_ready,
    output reg  signed [W-1:0] sin,
    output reg  signed [W-1:0] cos
);
    localparam ZF = ((PW > W) ? PW : W) + G;
    localparam ZW = ZF - 2;
    localparam XW = W + G;
    localparam XF = XW - 2;
    localparam integer LAST = N + 1;

    reg  [5:0]           step;
    reg  [1:0]           q;
    reg  signed [XW-1:0] x, y;
    reg  signed [ZW-1:0] z;

    wire finish = (step == LAST[5:0]) && (!out_valid || out_ready);
    wire idle   = (step == 6'd0);
    wire rotate = !idle && (step != LAST[5:0]);
    assign in_ready = idle || finish;
    wire take = in_valid && in_ready;

    wire [1:0]           quad;
    wire signed [ZW-1:0] z0, zn;
    wire [XF-1:0]        inv_k;
    wire [ZW-1:0]        a;
    wire signed [XW-1:0] xn, yn;
    cordic_fold #(.PW(PW), .ZF(ZF)) u_fold (.phase(phase), .quad(quad), .z(z0));
    cordic_gain #(.N(N), .XF(XF))   u_gain (.inv_k(inv_k));
    cordic_atan #(.ZF(ZF), .ZW(ZW)) u_atan (.i(step), .angle(a));
    cordic_rot  #(.XW(XW), .ZW(ZW)) u_rot (.i(step), .angle(a),
        .x(x), .y(y), .z(z), .xn(xn), .yn(yn), .zn(zn));

    always @(posedge clk or negedge rst_n)
        if (!rst_n)      step <= 6'd0;
        else if (take)   step <= 6'd1;
        else if (finish) step <= 6'd0;
        else if (rotate) step <= step + 6'd1;

    always @(posedge clk)
        if (take) begin
            q <= quad;
            x <= $signed({2'b00, inv_k});
            y <= {XW{1'b0}};
            z <= z0;
        end else if (rotate) begin
            x <= xn;
            y <= yn;
            z <= zn;
        end

    wire signed [W-1:0] c_out, s_out;
    cordic_unfold #(.W(W), .G(G)) u_unfold (.x(x), .y(y), .quad(q), .cos(c_out), .sin(s_out));

    always @(posedge clk or negedge rst_n)
        if (!rst_n)         out_valid <= 1'b0;
        else if (finish)    out_valid <= 1'b1;
        else if (out_ready) out_valid <= 1'b0;
    always @(posedge clk)
        if (finish) begin
            cos <= c_out;
            sin <= s_out;
        end
endmodule
