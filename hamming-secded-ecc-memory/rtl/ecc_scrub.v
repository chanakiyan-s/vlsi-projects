`timescale 1ns/1ps
// =============================================================================
// Background scrubber: walks through the memory, one read every `gap` clocks or
// more. It uses clocks that nobody else wants. If the bus stays busy for PATIENCE
// clocks it raises `force_slot`, and the memory keeps one clock free for it.
// =============================================================================
module ecc_scrub #(
    parameter AW       = 8,
    parameter PATIENCE = 16
)(
    input  wire          clk,
    input  wire          rst_n,
    input  wire          en,
    input  wire [15:0]   gap,
    input  wire          slot,         // the RAM port is free in this clock
    output wire          go,           // read `addr` in this clock
    output reg  [AW-1:0] addr,
    output reg           force_slot,
    output reg           pass_done     // pulse: the whole memory has been read
);
    localparam PW = $clog2(PATIENCE + 1);
    reg          pend;
    reg [15:0]   cnt;
    reg [PW-1:0] age;

    assign go = pend && en && slot;

    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin
            pend <= 1'b0; cnt <= 0; age <= 0;
            addr <= 0; force_slot <= 1'b0; pass_done <= 1'b0;
        end else begin
            pass_done <= go && (&addr);
            if (go || !en) begin
                pend <= 1'b0; cnt <= 0; age <= 0; force_slot <= 1'b0;
                if (go) addr <= addr + 1'b1;
            end else if (!pend) begin
                if (cnt >= gap) pend <= 1'b1;
                else            cnt  <= cnt + 1'b1;
            end else if (age == PATIENCE[PW-1:0]) force_slot <= 1'b1;
            else                                  age <= age + 1'b1;
        end
endmodule
