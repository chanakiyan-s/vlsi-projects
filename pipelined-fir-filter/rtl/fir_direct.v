`timescale 1ns/1ps
// =============================================================================
// Direct form: the textbook drawing, and the baseline for the comparison
// -----------------------------------------------------------------------------
// Delay line -> N multipliers -> a chain of N-1 adders -> rounding, all in ONE
// clock. Correct, but by far the longest path of the four. Latency 2 clocks.
// =============================================================================
module fir_direct #(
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
    localparam AW = DW + CW + $clog2(N);

    wire go = !out_valid || out_ready;
    assign in_ready = go;

    reg v;
    always @(posedge clk or negedge rst_n)
        if (!rst_n)  begin v <= 1'b0;     out_valid <= 1'b0; end
        else if (go) begin v <= in_valid; out_valid <= v;    end

    genvar k;
    generate
        for (k = 0; k < N; k = k + 1) begin : g_tap
            localparam signed [CW-1:0] H = COEFS[k*CW +: CW];
            reg  signed [DW-1:0] x;                     // the input k samples ago
            wire signed [AW-1:0] sum;
            wire signed [DW+CW-1:0] p = x * H;
            // the delay line is reset: old samples would leak into new results
            if (k == 0) begin : g_first
                always @(posedge clk or negedge rst_n)
                    if (!rst_n)              x <= {DW{1'b0}};
                    else if (go && in_valid) x <= in_data;
                assign sum = AW'(p);
            end else begin : g_next
                always @(posedge clk or negedge rst_n)
                    if (!rst_n)              x <= {DW{1'b0}};
                    else if (go && in_valid) x <= g_tap[k-1].x;
                assign sum = g_tap[k-1].sum + AW'(p);
            end
        end
    endgenerate

    wire signed [DW-1:0] r;
    wire                 s;
    fir_round #(.IW(AW), .SH(CW-1), .OW(DW)) u_round (.in(g_tap[N-1].sum), .out(r), .sat(s));
    always @(posedge clk)
        if (go && v) begin out_data <= r; out_sat <= s; end
endmodule
