`timescale 1ns/1ps
// Event counter crossing. The source may give events in back-to-back cycles. The
// destination gets one d_event cycle for each of them, in its own time. Up to
// 2**W - 1 events can be on the way, and s_ready drops when that limit is reached.
// It is an asynchronous FIFO without the memory, useful for credits.
module cdc_event #(parameter W = 4, parameter STAGES = 2) (
    input  wire s_clk, s_rst_n,
    input  wire s_event,
    output wire s_ready,
    input  wire d_clk, d_rst_n,
    output reg  d_event
);
    localparam [W-1:0] ONE = 1;
    genvar i;
    // ------------------------------------------------------------ source side
    reg  [W-1:0] sb, sg;
    wire [W-1:0] dg_x, dg_s, db_s;
    generate for (i = 0; i < W; i = i + 1) begin : g_b assign db_s[i] = ^(dg_s >> i); end endgenerate
    wire [W-1:0] flight  = sb - db_s;
    assign       s_ready = (flight != {W{1'b1}});
    wire [W-1:0] sb_n    = sb + ONE;
    always @(posedge s_clk or negedge s_rst_n)
        if (!s_rst_n)                begin sb <= {W{1'b0}}; sg <= {W{1'b0}}; end
        else if (s_event && s_ready) begin sb <= sb_n;      sg <= sb_n ^ (sb_n >> 1); end

    // ------------------------------------------------------- destination side
    reg  [W-1:0] db, dg;
    wire [W-1:0] sg_x, sg_d;
    wire [W-1:0] db_n = db + ONE;
    wire         more = (sg_d != dg);
    always @(posedge d_clk or negedge d_rst_n)
        if (!d_rst_n) begin
            db <= {W{1'b0}}; dg <= {W{1'b0}}; d_event <= 1'b0;
        end else begin
            d_event <= more;
            if (more) begin db <= db_n; dg <= db_n ^ (db_n >> 1); end
        end

    cdc_net  #(.W(W), .GRAY(1)) u_sgx (.i(sg), .o(sg_x));
    cdc_net  #(.W(W), .GRAY(1)) u_dgx (.i(dg), .o(dg_x));
    cdc_sync #(.W(W), .STAGES(STAGES)) u_sg (.clk(d_clk), .rst_n(d_rst_n), .d(sg_x), .q(sg_d));
    cdc_sync #(.W(W), .STAGES(STAGES)) u_dg (.clk(s_clk), .rst_n(s_rst_n), .d(dg_x), .q(dg_s));
endmodule
