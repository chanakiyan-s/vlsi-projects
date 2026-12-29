`timescale 1ns/1ps
// =============================================================================
// Pipelined CORDIC: one result every clock, N+2 clocks after its angle
// -----------------------------------------------------------------------------
// Register stages: 1 fold, N rotations, 1 round. All stages move together. When
// a finished result is refused (out_valid && !out_ready) everything stops.
// Only the valid bits are reset. A data register loads only when real data
// arrives, so an idle pipeline does not toggle.
// =============================================================================
module cordic_pipe #(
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
    localparam ZW = ZF - 2;                 // z stays within -1/8 to +1/8 turn
    localparam XW = W + G;
    localparam XF = XW - 2;

    wire go = !out_valid || out_ready;
    assign in_ready = go;

    // stage k holds the vector after k rotations
    reg                  v [0:N];
    reg  [1:0]           q [0:N];
    reg  signed [XW-1:0] x [0:N];
    reg  signed [XW-1:0] y [0:N];
    reg  signed [ZW-1:0] z [0:N-1];         // the last rotation needs no new z

    wire [1:0]           quad;
    wire signed [ZW-1:0] z0;
    wire [XF-1:0]        inv_k;
    cordic_fold #(.PW(PW), .ZF(ZF)) u_fold (.phase(phase), .quad(quad), .z(z0));
    cordic_gain #(.N(N), .XF(XF))   u_gain (.inv_k(inv_k));

    always @(posedge clk or negedge rst_n)
        if (!rst_n)  v[0] <= 1'b0;
        else if (go) v[0] <= in_valid;
    always @(posedge clk)
        if (go && in_valid) begin
            q[0] <= quad;
            x[0] <= $signed({2'b00, inv_k});
            y[0] <= {XW{1'b0}};
            z[0] <= z0;
        end

    genvar k;
    generate
        for (k = 1; k <= N; k = k + 1) begin : g_step
            wire [ZW-1:0]        a;
            wire signed [XW-1:0] xn, yn;
            wire signed [ZW-1:0] zn;
            cordic_atan #(.ZF(ZF), .ZW(ZW)) u_atan (.i(k[5:0]), .angle(a));
            cordic_rot  #(.XW(XW), .ZW(ZW)) u_rot (.i(k[5:0]), .angle(a),
                .x(x[k-1]), .y(y[k-1]), .z(z[k-1]), .xn(xn), .yn(yn), .zn(zn));

            always @(posedge clk or negedge rst_n)
                if (!rst_n)  v[k] <= 1'b0;
                else if (go) v[k] <= v[k-1];
            always @(posedge clk)
                if (go && v[k-1]) begin
                    q[k] <= q[k-1];
                    x[k] <= xn;
                    y[k] <= yn;
                end
            if (k < N) begin : g_z
                always @(posedge clk) if (go && v[k-1]) z[k] <= zn;
            end else begin : g_no_z
                /* verilator lint_off UNUSEDSIGNAL */
                wire unused = &{1'b0, zn};
                /* verilator lint_on UNUSEDSIGNAL */
            end
        end
    endgenerate

    wire signed [W-1:0] c_out, s_out;
    cordic_unfold #(.W(W), .G(G)) u_unfold (.x(x[N]), .y(y[N]), .quad(q[N]), .cos(c_out), .sin(s_out));

    always @(posedge clk or negedge rst_n)
        if (!rst_n)  out_valid <= 1'b0;
        else if (go) out_valid <= v[N];
    always @(posedge clk)
        if (go && v[N]) begin
            cos <= c_out;
            sin <= s_out;
        end
endmodule
