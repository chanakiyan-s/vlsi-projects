`timescale 1ns/1ps
// =============================================================================
// Folded, fully pipelined form for symmetric coefficients: h[k] = h[N-1-k]
// -----------------------------------------------------------------------------
// h*a + h*b = h*(a+b): add the two samples first and use one multiplier for both.
// Registers: delay line, pre-adder, product, every adder tree level, round.
// Latency 4 + ceil(log2(ceil(N/2))) clocks, 8 for N = 32.
// =============================================================================
module fir_symmetric #(
    parameter N  = 32,
    parameter DW = 16,
    parameter CW = 16,
    parameter [N*CW-1:0] COEFS = 0
)(
    input  wire                 clk,
    input  wire                 rst_n,
    input  wire                 in_valid,
    output wire                 in_ready,
    input  wire signed [DW-1:0] in_data,
    output reg                  out_valid,
    input  wire                 out_ready,
    output reg  signed [DW-1:0] out_data,
    output reg                  out_sat
);
    localparam M  = (N + 1) / 2;            // multipliers
    localparam LV = $clog2(M);              // adder tree levels
    localparam PW = DW + CW + 1;            // the pre-adder adds one bit

    wire go = !out_valid || out_ready;
    assign in_ready = go;

    // v[0] delay line, v[1] pre-adder, v[2] product, v[2+l] tree level l
    reg [LV+2:0] v;
    always @(posedge clk or negedge rst_n)
        if (!rst_n)  {out_valid, v} <= {(LV+4){1'b0}};
        else if (go) {out_valid, v} <= {v, in_valid};

    genvar k, l;
    generate
        for (k = 0; k < N; k = k + 1) begin : g_dly
            reg signed [DW-1:0] x;
            if (k == 0) begin : g_first
                always @(posedge clk or negedge rst_n)
                    if (!rst_n)              x <= {DW{1'b0}};
                    else if (go && in_valid) x <= in_data;
            end else begin : g_next
                always @(posedge clk or negedge rst_n)
                    if (!rst_n)              x <= {DW{1'b0}};
                    else if (go && in_valid) x <= g_dly[k-1].x;
            end
        end

        for (k = 0; k < M; k = k + 1) begin : g_mul
            localparam signed [CW-1:0] H = COEFS[k*CW +: CW];
            if (H != COEFS[(N-1-k)*CW +: CW]) begin : g_check
                // stops elaboration on purpose: these coefficients need another ARCH
                fir_symmetric_needs_symmetric_coefficients u_error ();
            end
            reg signed [DW:0]   pre;
            reg signed [PW-1:0] p;
            if (k == N-1-k) begin : g_middle            // odd N: the centre tap has no partner
                always @(posedge clk) if (go && v[0]) pre <= (DW+1)'(g_dly[k].x);
            end else begin : g_pair
                always @(posedge clk) if (go && v[0]) pre <= g_dly[k].x + g_dly[N-1-k].x;
            end
            always @(posedge clk) if (go && v[1]) p <= pre * H;
        end

        // Adder tree. Level l has CNT words, one bit wider than the words of the level below.
        for (l = 0; l <= LV; l = l + 1) begin : g_lvl
            localparam LB    = (l == 0) ? 0 : l - 1;    // the level below
            localparam CNT   = (M + (1 << l)  - 1) >> l;
            localparam BELOW = (M + (1 << LB) - 1) >> LB;
            for (k = 0; k < CNT; k = k + 1) begin : g_n
                wire signed [PW+l-1:0] s;
                if (l == 0) begin : g_leaf
                    assign s = g_mul[k].p;
                end else begin : g_node
                    reg signed [PW+l-1:0] q;
                    if (2*k + 1 < BELOW) begin : g_add
                        always @(posedge clk) if (go && v[l+1]) q <= g_lvl[l-1].g_n[2*k].s + g_lvl[l-1].g_n[2*k+1].s;
                    end else begin : g_pass             // odd count: the last one just waits a clock
                        always @(posedge clk) if (go && v[l+1]) q <= (PW+l)'(g_lvl[l-1].g_n[2*k].s);
                    end
                    assign s = q;
                end
            end
        end
    endgenerate

    wire signed [DW-1:0] r;
    wire                 s;
    fir_round #(.IW(PW+LV), .SH(CW-1), .OW(DW)) u_round (.in(g_lvl[LV].g_n[0].s), .out(r), .sat(s));
    always @(posedge clk)
        if (go && v[LV+2]) begin out_data <= r; out_sat <= s; end
endmodule
