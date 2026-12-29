`timescale 1ns/1ps
// =============================================================================
// Clock generator: pick a source, divide it, gate it
//   clk_i[N] -> clkmux_safe -> clkdiv -> icg -> clk_o
// All control inputs are synchronous to cclk.
// =============================================================================
module clkgen_top #(
    parameter N       = 4,
    parameter SW      = 2,
    parameter W       = 8,
    parameter FW      = 4,
    parameter TIMEOUT = 255
)(
    input  wire          cclk,
    input  wire          arst_n,        // asynchronous
    input  wire [N-1:0]  clk_i,
    // source select
    input  wire [SW-1:0] sel,
    output wire [SW-1:0] active,
    output wire          ready,
    output wire          forced_off,
    output wire          no_clock,
    // ratio: taken when div_valid and div_ready are both high
    input  wire          div_valid,
    output wire          div_ready,
    input  wire [W-1:0]  div_int,
    input  wire [FW-1:0] div_frac,
    // output gate
    input  wire          gate_en,
    output wire          clk_src,       // mux output
    output wire          clk_div,       // divider output, not gated
    output wire          clk_o          // divider output, gated
);
    wire crst_n, drst_n;
    reset_sync u_crst (.clk(cclk),    .arst_n(arst_n), .rst_n(crst_n));
    reset_sync u_drst (.clk(clk_src), .arst_n(arst_n), .rst_n(drst_n));

    clkmux_safe #(.N(N), .SW(SW), .TIMEOUT(TIMEOUT)) u_mux (
        .cclk(cclk), .rst_n(crst_n), .sel(sel), .clk_i(clk_i), .clk_o(clk_src),
        .active(active), .ready(ready), .forced_off(forced_off), .no_clock(no_clock));

    // ---- ratio crosses to clk_src with a toggle handshake. The data is held
    //      still from the request until the answer, so it needs no synchroniser.
    reg           req_t;
    reg  [W-1:0]  h_int;
    reg  [FW-1:0] h_frac;
    wire          ack_c;
    reg           ack_t, seen_t;
    wire          req_s;
    assign div_ready = (req_t == ack_c);
    always @(posedge cclk or negedge crst_n)
        if (!crst_n) begin req_t <= 1'b0; h_int <= 0; h_frac <= 0; end
        else if (div_valid && div_ready) begin
            req_t <= !req_t; h_int <= div_int; h_frac <= div_frac;
        end

    sync_2ff u_req (.clk(clk_src), .rst_n(drst_n), .d(req_t), .q(req_s));
    sync_2ff u_ack (.clk(cclk),    .rst_n(crst_n), .d(ack_t), .q(ack_c));

    wire div_busy, tick;
    wire load = (req_s != seen_t);
    always @(posedge clk_src or negedge drst_n)
        if (!drst_n) begin seen_t <= 1'b0; ack_t <= 1'b0; end
        else begin
            seen_t <= req_s;
            if (!load && !div_busy) ack_t <= seen_t;    // answer when it is in use
        end

    clkdiv #(.W(W), .FW(FW)) u_div (
        .clk(clk_src), .rst_n(drst_n), .div_load(load), .div_int(h_int), .div_frac(h_frac),
        .div_busy(div_busy), .tick(tick), .clk_o(clk_div));

    // ---- output gate
    wire grst_n, gate_s;
    reset_sync u_grst (.clk(clk_div), .arst_n(arst_n), .rst_n(grst_n));
    sync_2ff   u_gate (.clk(clk_div), .rst_n(grst_n), .d(gate_en), .q(gate_s));
    icg        u_icg  (.clk(clk_div), .en(gate_s), .gclk(clk_o));
endmodule
