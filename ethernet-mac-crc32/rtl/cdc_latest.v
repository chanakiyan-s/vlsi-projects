`timescale 1ns/1ps
// Sends a multi-bit value to another clock domain with a toggle handshake.
// `hold` stays still from the request until the acknowledge comes back, so all
// its bits are stable when the other side copies them.
// If values arrive faster than the handshake, only the newest one is sent. That
// is the right behaviour for a pointer or a pause request, not for a data stream.
module cdc_latest #(parameter W = 8) (
    input  wire         src_clk,
    input  wire         src_rst_n,
    input  wire         src_valid,
    input  wire [W-1:0] src_data,
    input  wire         dst_clk,
    input  wire         dst_rst_n,
    output reg          dst_valid,   // one-cycle pulse, dst_data is new
    output reg  [W-1:0] dst_data     // keeps its value between pulses
);
    reg          pend, req, seen;
    reg  [W-1:0] pdata, hold;
    wire         ack_s, req_s;
    wire         busy = req ^ ack_s;

    always @(posedge src_clk or negedge src_rst_n)
        if (!src_rst_n) begin
            pend <= 1'b0; req <= 1'b0; pdata <= 0; hold <= 0;
        end else begin
            if (pend && !busy) begin
                hold <= pdata;
                req  <= ~req;
                pend <= 1'b0;
            end
            if (src_valid) begin
                pdata <= src_data;
                pend  <= 1'b1;
            end
        end

    sync_2ff #(.W(1)) u_req (.clk(dst_clk), .rst_n(dst_rst_n), .d(req),  .q(req_s));
    sync_2ff #(.W(1)) u_ack (.clk(src_clk), .rst_n(src_rst_n), .d(seen), .q(ack_s));

    always @(posedge dst_clk or negedge dst_rst_n)
        if (!dst_rst_n) begin
            seen <= 1'b0; dst_valid <= 1'b0; dst_data <= 0;
        end else begin
            dst_valid <= req_s ^ seen;
            seen      <= req_s;
            if (req_s ^ seen) dst_data <= hold;
        end
endmodule
