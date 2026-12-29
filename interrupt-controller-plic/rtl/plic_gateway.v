`timescale 1ns/1ps
// =============================================================================
// Gateway: turns one interrupt line into interrupt REQUESTS, one at a time.
//
//   IDLE ----want----> PENDING ----claim----> IN SERVICE ----complete----> IDLE
//
// While a request is pending or in service, no second request of the same source
// can start. So a level line that stays high until the handler has served the
// device does not interrupt again and again.
//
// EDGE = 0  level: a request starts whenever the line is high in IDLE
// EDGE = 1  edge:  a request starts for each rising edge. Edges that arrive while
//           the source is busy are counted (up to 2^CNT_W - 1), then sent one by one.
//           CNT_W = 0: such edges are lost.
// =============================================================================
module plic_gateway #(parameter EDGE = 0, CNT_W = 2) (
    input  wire clk, rst_n,
    input  wire line,                 // synchronised interrupt line
    input  wire claim,                // this source is claimed now
    input  wire complete,             // a valid completion for this source
    output reg  pending
);
    reg  busy;                        // in service
    wire idle = !pending && !busy;
    wire want;
    wire take = idle && want;

    generate
        if (EDGE == 0) begin : g_level
            assign want = line;
        end else begin : g_edge
            reg  line_q;
            wire rise = line && !line_q;
            always @(posedge clk or negedge rst_n)
                if (!rst_n) line_q <= 1'b0; else line_q <= line;
            if (CNT_W == 0) begin : g_nocnt
                assign want = rise;
            end else begin : g_cnt
                reg [CNT_W-1:0] waiting;          // edges that still need a request
                assign want = rise || (waiting != 0);
                always @(posedge clk or negedge rst_n)
                    if (!rst_n)                              waiting <= {CNT_W{1'b0}};
                    else if (take && !rise)                  waiting <= waiting - 1'b1;
                    else if (!take && rise && !(&waiting))   waiting <= waiting + 1'b1;
            end
        end
    endgenerate

    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin
            pending <= 1'b0;
            busy    <= 1'b0;
        end else begin
            if (take)       pending <= 1'b1;
            else if (claim) pending <= 1'b0;
            if (claim)         busy <= 1'b1;
            else if (complete) busy <= 1'b0;      // without effect if not in service
        end
endmodule
