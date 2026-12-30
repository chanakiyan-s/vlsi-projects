// Core plus guard. Swap the core for a third-party one: the guard does not trust it.
module present80_secure (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        in_valid,
    output wire        in_ready,
    input  wire [79:0] in_key,
    input  wire [63:0] in_pt,
    output wire        out_valid,
    input  wire        out_ready,
    output wire [63:0] out_ct,
    output wire [2:0]  alarm
);
    wire        c_in_valid, c_in_ready, c_out_valid, c_out_ready;
    wire [79:0] c_in_key;
    wire [63:0] c_in_pt, c_out_ct;

    present80_guard u_guard (.clk(clk), .rst_n(rst_n),
        .u_in_valid(in_valid), .u_in_ready(in_ready), .u_in_key(in_key), .u_in_pt(in_pt),
        .u_out_valid(out_valid), .u_out_ready(out_ready), .u_out_ct(out_ct),
        .c_in_valid(c_in_valid), .c_in_ready(c_in_ready), .c_in_key(c_in_key), .c_in_pt(c_in_pt),
        .c_out_valid(c_out_valid), .c_out_ready(c_out_ready), .c_out_ct(c_out_ct),
        .alarm(alarm));

    present80_core u_core (.clk(clk), .rst_n(rst_n),
        .in_valid(c_in_valid), .in_ready(c_in_ready), .in_key(c_in_key), .in_pt(c_in_pt),
        .out_valid(c_out_valid), .out_ready(c_out_ready), .out_ct(c_out_ct));
endmodule
