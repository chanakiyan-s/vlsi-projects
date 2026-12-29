// N x N weight-stationary array with its input skew registers.
// Input: whole rows, all bytes in the same clock. Row r of the array gets its byte r clocks later,
// column c gets its weights c clocks later. Column c delivers its sum N + 1 + c clocks after the input row.
module ws_array #(
    parameter N = 8, parameter FAST = 1, parameter RW = 3, parameter SW = 19
) (
    input  wire            clk, rst_n,
    input  wire            swap,            // first activation row of a tile
    input  wire [8*N-1:0]  a_row,
    input  wire            wv,
    input  wire [RW-1:0]   wr,
    input  wire [8*N-1:0]  w_row,
    output wire [SW*N-1:0] s_col            // skewed: column c is c clocks later than column 0
);
    wire signed [7:0]    a  [0:N-1][0:N];
    wire                 sw [0:N-1][0:N];
    wire                 v  [0:N][0:N-1] /*verilator split_var*/;
    wire        [RW-1:0] t  [0:N][0:N-1] /*verilator split_var*/;
    wire signed [7:0]    w  [0:N][0:N-1];
    wire signed [SW-1:0] s  [0:N][0:N-1];

    genvar r, c;
    generate
        for (r = 0; r < N; r = r + 1) begin : g_row
            delay #(.W(8), .D(r))          u_a (.clk(clk), .rst_n(rst_n), .d(a_row[8*r +: 8]), .q(a[r][0]));
            delay #(.W(1), .D(r), .RST(1)) u_s (.clk(clk), .rst_n(rst_n), .d(swap), .q(sw[r][0]));
            for (c = 0; c < N; c = c + 1) begin : g_col
                pe #(.FAST(FAST), .ROW(r), .RW(RW), .SW(SW)) u_pe (
                    .clk(clk), .rst_n(rst_n),
                    .a_in(a[r][c]), .swap_in(sw[r][c]), .a_out(a[r][c+1]), .swap_out(sw[r][c+1]),
                    .wv_in(v[r][c]), .wr_in(t[r][c]), .w_in(w[r][c]),
                    .wv_out(v[r+1][c]), .wr_out(t[r+1][c]), .w_out(w[r+1][c]),
                    .s_in(s[r][c]), .s_out(s[r+1][c]));
            end
        end
        for (c = 0; c < N; c = c + 1) begin : g_edge
            delay #(.W(8),  .D(c))          u_w (.clk(clk), .rst_n(rst_n), .d(w_row[8*c +: 8]), .q(w[0][c]));
            delay #(.W(RW), .D(c))          u_t (.clk(clk), .rst_n(rst_n), .d(wr), .q(t[0][c]));
            delay #(.W(1),  .D(c), .RST(1)) u_v (.clk(clk), .rst_n(rst_n), .d(wv), .q(v[0][c]));
            assign s[0][c] = {SW{1'b0}};
            assign s_col[SW*c +: SW] = s[N][c];
        end
    endgenerate
endmodule
