`timescale 1ns/1ps
// =============================================================================
// Bit-reversed to natural order, with ONE buffer of N words
// -----------------------------------------------------------------------------
//  The usual solution is two buffers used in turn. One is enough: every word
//  that is read frees its place for the next frame's word in the same clock.
//  Frame 0 is written at address l and read at rev(n). So frame 1's word l must
//  go to rev(l), and is read at rev(rev(n)) = n. Then the pattern repeats.
//  Reading starts when a frame is complete and doesn't need more input.
// =============================================================================
module bitrev_buffer #(
    parameter LOGN = 8,
    parameter DW   = 40
)(
    input  wire          clk,
    input  wire          rst_n,
    input  wire          ce,
    input  wire          in_valid,
    input  wire [DW-1:0] in_data,
    output reg           out_valid,
    output reg  [DW-1:0] out_data
);
    function [LOGN-1:0] rev(input [LOGN-1:0] v);
        integer i;
        for (i = 0; i < LOGN; i = i + 1) rev[i] = v[LOGN-1-i];
    endfunction

    reg [LOGN-1:0] wcnt, rcnt;
    reg            wflip, rflip, reading;
    reg [DW-1:0]   mem [0:(1<<LOGN)-1];

    wire [LOGN-1:0] waddr = wflip ? rev(wcnt) : wcnt;
    wire [LOGN-1:0] raddr = rflip ? rcnt : rev(rcnt);

    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin
            wcnt      <= 0;
            rcnt      <= 0;
            wflip     <= 1'b0;
            rflip     <= 1'b0;
            reading   <= 1'b0;
            out_valid <= 1'b0;
        end else if (ce) begin
            out_valid <= reading;
            if (reading) begin
                rcnt    <= rcnt + 1'b1;
                reading <= !(&rcnt);
            end
            if (in_valid) begin
                wcnt <= wcnt + 1'b1;
                if (&wcnt) begin
                    wflip   <= !wflip;
                    rflip   <= wflip;
                    reading <= 1'b1;
                end
            end
        end

    // Read and write may use the same address: the read gets the OLD word
    always @(posedge clk) if (ce) begin
        out_data <= mem[raddr];
        if (in_valid) mem[waddr] <= in_data;
    end

`ifdef FORMAL
    // While a frame is read, the next one may only fill places already read
    always @(*) if (rst_n && reading) begin
        assert (wcnt <= rcnt);
        assert (wflip != rflip);               // so waddr(l) == raddr(l)
    end
`endif
endmodule
