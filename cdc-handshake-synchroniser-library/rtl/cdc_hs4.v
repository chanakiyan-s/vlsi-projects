`timescale 1ns/1ps
// Four-phase handshake for a data word (return to zero):
//   req up -> ack up -> req down -> ack down.
// Only req and ack are synchronised. The data is held still while req is high, so
// it has settled long before the destination looks at it.
module cdc_hs4 #(parameter DW = 8, parameter STAGES = 2) (
    input  wire          s_clk, s_rst_n,
    input  wire          s_valid,
    output wire          s_ready,
    input  wire [DW-1:0] s_data,
    input  wire          d_clk, d_rst_n,
    output reg           d_valid,
    input  wire          d_ready,
    output reg  [DW-1:0] d_data
);
    // ------------------------------------------------------------ source side
    reg           req;
    reg  [DW-1:0] hold;
    wire          ack_s;
    assign s_ready = !req && !ack_s;
    always @(posedge s_clk or negedge s_rst_n)
        if (!s_rst_n)                req <= 1'b0;
        else if (s_valid && s_ready) req <= 1'b1;
        else if (ack_s)              req <= 1'b0;
    always @(posedge s_clk) if (s_valid && s_ready) hold <= s_data;

    // ------------------------------------------------------- destination side
    reg           ack;
    wire          req_d;
    wire [DW-1:0] held_x;
    cdc_net #(.W(DW)) u_data (.i(hold), .o(held_x));
    wire take = req_d && !ack && (!d_valid || d_ready);
    always @(posedge d_clk or negedge d_rst_n)
        if (!d_rst_n) begin
            ack <= 1'b0; d_valid <= 1'b0;
        end else begin
            if (take)        ack <= 1'b1;
            else if (!req_d) ack <= 1'b0;
            if (take)         d_valid <= 1'b1;
            else if (d_ready) d_valid <= 1'b0;
        end
    always @(posedge d_clk) if (take) d_data <= held_x;

    cdc_sync #(.STAGES(STAGES)) u_req (.clk(d_clk), .rst_n(d_rst_n), .d(req), .q(req_d));
    cdc_sync #(.STAGES(STAGES)) u_ack (.clk(s_clk), .rst_n(s_rst_n), .d(ack), .q(ack_s));
endmodule
