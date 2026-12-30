`timescale 1ns/1ps
// Synchroniser for one interrupt line. STAGES = 0 is only for lines that already
// come from flip-flops on the same clock.
module irq_sync #(parameter STAGES = 2) (
    input  wire clk, rst_n, d,
    output wire q
);
    generate
        if (STAGES == 0) begin : g_wire
            assign q = d;
        end else if (STAGES == 1) begin : g_one
            reg s;
            always @(posedge clk or negedge rst_n) if (!rst_n) s <= 1'b0; else s <= d;
            assign q = s;
        end else begin : g_many
            (* ASYNC_REG = "TRUE" *) reg [STAGES-1:0] s;
            always @(posedge clk or negedge rst_n)
                if (!rst_n) s <= {STAGES{1'b0}};
                else        s <= {s[STAGES-2:0], d};
            assign q = s[STAGES-1];
        end
    endgenerate
endmodule
