`timescale 1ns/1ps
// =============================================================================
// Transposed form: the registers sit between the adders
// -----------------------------------------------------------------------------
// Every new sample goes to all multipliers at once. Each product is added to the
// partial sum coming from the next tap. There is only one adder between two
// registers, whatever N is. The price: one input drives N multipliers.
// Latency 4 clocks: input, product, sum, round.
// =============================================================================
module fir_transposed #(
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

    reg v1, v2, v3;
    always @(posedge clk or negedge rst_n)
        if (!rst_n)  {out_valid, v3, v2, v1} <= 4'b0;
        else if (go) {out_valid, v3, v2, v1} <= {v3, v2, v1, in_valid};

    reg signed [DW-1:0] x;
    always @(posedge clk) if (go && in_valid) x <= in_data;

    genvar k;
    generate
        for (k = N-1; k >= 0; k = k - 1) begin : g_tap
            localparam signed [CW-1:0] H = COEFS[k*CW +: CW];
            reg  signed [DW+CW-1:0] p;
            reg  signed [AW-1:0]    sum;                // here the history lives
            wire signed [AW-1:0]    from_next;
            if (k == N-1) begin : g_last
                assign from_next = {AW{1'b0}};
            end else begin : g_other
                assign from_next = g_tap[k+1].sum;
            end
            always @(posedge clk) if (go && v1) p <= x * H;
            always @(posedge clk or negedge rst_n)
                if (!rst_n)        sum <= {AW{1'b0}};
                else if (go && v2) sum <= from_next + AW'(p);
        end
    endgenerate

    wire signed [DW-1:0] r;
    wire                 s;
    fir_round #(.IW(AW), .SH(CW-1), .OW(DW)) u_round (.in(g_tap[0].sum), .out(r), .sat(s));
    always @(posedge clk)
        if (go && v3) begin out_data <= r; out_sat <= s; end
endmodule
