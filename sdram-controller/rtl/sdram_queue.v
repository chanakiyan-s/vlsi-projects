`timescale 1ns/1ps
// =============================================================================
// Request queue. Entry 0 is the oldest. All entries are visible at once, so the
// scheduler can prepare banks for requests that are still waiting.
// =============================================================================
module sdram_queue #(
    parameter W     = 32,
    parameter DEPTH = 4
)(
    input  wire               clk,
    input  wire               rst_n,
    input  wire               push,         // ignored when full
    input  wire [W-1:0]       din,
    input  wire               pop,          // removes entry 0
    output wire               ready,
    output reg  [DEPTH-1:0]   valid,
    output wire [W*DEPTH-1:0] entries
);
    localparam [DEPTH-1:0] FIRST = 1;
    reg [W-1:0] mem [0:DEPTH-1];
    wire take = push && ready;
    assign ready = !valid[DEPTH-1];

    // Where a new word lands: the first free place after a possible shift
    wire [DEPTH-1:0] kept = pop ? (valid >> 1) : valid;
    wire [DEPTH-1:0] slot = ~kept & ((kept << 1) | FIRST);

    always @(posedge clk or negedge rst_n)
        if (!rst_n) valid <= {DEPTH{1'b0}};
        else        valid <= kept | (take ? slot : {DEPTH{1'b0}});

    genvar i;
    generate for (i = 0; i < DEPTH; i = i + 1) begin : g
        assign entries[i*W +: W] = mem[i];
        if (i < DEPTH-1) begin : mid
            always @(posedge clk)
                if (take && slot[i]) mem[i] <= din;
                else if (pop)        mem[i] <= mem[i+1];
        end else begin : last
            always @(posedge clk)
                if (take && slot[i]) mem[i] <= din;
        end
    end endgenerate
endmodule
