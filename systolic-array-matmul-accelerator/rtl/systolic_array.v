`timescale 1ns/1ps
// =============================================================================
// N x N Output-Stationary Systolic Array Matrix Multiplier   C = A x B
// -----------------------------------------------------------------------------
//  * Same dataflow idea used by Google TPU style matrix units.
//  * Matrices are loaded in parallel (flattened buses), then the controller
//    streams rows of A from the left and columns of B from the top with a
//    diagonal skew so that A[i][k] and B[k][j] meet in PE(i,j) on the same cycle.
//  * Latency: 3N-2 compute cycles + 1 cycle to raise done.
//
//  Flattening convention (row-major):
//     A[i][k] = a_flat[(i*N+k)*DW +: DW]
//     B[k][j] = b_flat[(k*N+j)*DW +: DW]
//     C[i][j] = c_flat[(i*N+j)*ACW +: ACW]
// =============================================================================
module systolic_array #(
    parameter N   = 4,
    parameter DW  = 8,
    parameter ACW = 32
)(
    input  wire                 clk,
    input  wire                 rst_n,
    input  wire                 start,
    input  wire [N*N*DW-1:0]    a_flat,
    input  wire [N*N*DW-1:0]    b_flat,
    output wire [N*N*ACW-1:0]   c_flat,
    output reg                  busy,
    output reg                  done
);
    localparam CYCLES = 3*N-2;
    localparam CW     = $clog2(CYCLES+1);

    // ------------------------------------------------------------------
    // Operand latches (so the host may change inputs after start)
    // ------------------------------------------------------------------
    reg [N*N*DW-1:0] a_q, b_q;
    reg [CW-1:0]     cnt;
    reg              clr;

    // ------------------------------------------------------------------
    // Control FSM : IDLE -> CLEAR -> RUN -> DONE
    // ------------------------------------------------------------------
    localparam S_IDLE = 2'd0, S_CLR = 2'd1, S_RUN = 2'd2;
    reg [1:0] state;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state <= S_IDLE; cnt <= 0; busy <= 1'b0; done <= 1'b0; clr <= 1'b0;
            a_q <= 0; b_q <= 0;
        end else begin
            done <= 1'b0;
            clr  <= 1'b0;
            case (state)
                S_IDLE: if (start) begin
                    a_q <= a_flat; b_q <= b_flat;
                    clr <= 1'b1; busy <= 1'b1; cnt <= 0;
                    state <= S_CLR;
                end
                S_CLR: state <= S_RUN;
                S_RUN: begin
                    if (cnt == CYCLES-1) begin
                        state <= S_IDLE; busy <= 1'b0; done <= 1'b1;
                    end
                    cnt <= cnt + 1'b1;
                end
                default: state <= S_IDLE;
            endcase
        end
    end

    wire en = (state == S_RUN);

    // ------------------------------------------------------------------
    // Skewed feeders: row i receives A[i][cnt-i], column j receives B[cnt-j][j]
    // ------------------------------------------------------------------
    wire signed [DW-1:0] feed_a [0:N-1];
    wire signed [DW-1:0] feed_b [0:N-1];

    genvar i, j;
    generate
        for (i = 0; i < N; i = i + 1) begin : g_feed
            wire signed [CW:0] ka = $signed({1'b0, cnt}) - i;   // k index for row i
            assign feed_a[i] = (en && ka >= 0 && ka < N) ?
                               a_q[(i*N + ka[CW-1:0])*DW +: DW] : {DW{1'b0}};
            assign feed_b[i] = (en && ka >= 0 && ka < N) ?
                               b_q[(ka[CW-1:0]*N + i)*DW +: DW] : {DW{1'b0}};
        end
    endgenerate

    // ------------------------------------------------------------------
    // PE mesh
    // ------------------------------------------------------------------
    wire signed [DW-1:0] a_h [0:N-1][0:N];   // horizontal links
    wire signed [DW-1:0] b_v [0:N][0:N-1];   // vertical links

    generate
        for (i = 0; i < N; i = i + 1) begin : g_row
            assign a_h[i][0] = feed_a[i];
            assign b_v[0][i] = feed_b[i];
            for (j = 0; j < N; j = j + 1) begin : g_col
                wire signed [ACW-1:0] acc;
                pe #(.DW(DW), .ACW(ACW)) u_pe (
                    .clk(clk), .rst_n(rst_n), .clr(clr), .en(en),
                    .a_in (a_h[i][j]),   .b_in (b_v[i][j]),
                    .a_out(a_h[i][j+1]), .b_out(b_v[i+1][j]),
                    .acc  (acc)
                );
                assign c_flat[(i*N+j)*ACW +: ACW] = acc;
            end
        end
    endgenerate
endmodule
