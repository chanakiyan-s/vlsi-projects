`timescale 1ps/1ps
// =============================================================================
// Knows nothing about the mux inside. It watches the input clocks and the output
// and applies one rule: every output pulse is one complete high phase of one
// input clock, and before it the output was low for that clock's whole low phase.
// `excuse` allows one early end of a pulse (a stopped clock that is cut off).
// =============================================================================
module clkmux_checker #(parameter N = 4) (
    input wire         on,
    input wire [N-1:0] clk_i,
    input wire         clk_o,
    input wire         excuse
);
    integer pulses = 0, bad = 0, excused = 0, i, shortest = 1_000_000_000;
    time    rise [0:N-1], fall [0:N-1];
    time    o_rise = 0, o_fall = 0;
    reg [N-1:0] src;                    // inputs that rose together with clk_o
    reg         ok, partial = 1'b0;     // checking began in the middle of a pulse
    initial for (i = 0; i < N; i = i + 1) begin rise[i] = 0; fall[i] = 0; end

    genvar g;
    generate for (g = 0; g < N; g = g + 1) begin : t
        always @(posedge clk_i[g]) rise[g] = $time;
        always @(negedge clk_i[g]) fall[g] = $time;
    end endgenerate

    always @(posedge clk_o) if (on) begin
        #0.0; ok = 1'b0; src = 0;
        for (i = 0; i < N; i = i + 1)
            if (rise[i] == $time) begin
                src[i] = 1'b1;
                if (o_fall <= fall[i]) ok = 1'b1;       // low phase was complete
            end
        if (src == 0 || !ok) bad = bad + 1;
        if (o_fall != 0 && $time - o_fall < shortest) shortest = $time - o_fall;
        pulses = pulses + 1;
        o_rise = $time;
    end
    always @(negedge clk_o) if (on) begin
        #0.0; ok = 1'b0;
        for (i = 0; i < N; i = i + 1)
            if (src[i] && fall[i] == $time && $time > o_rise) ok = 1'b1;
        if (partial) partial = 1'b0;
        else if (!ok) begin if (excuse) excused = excused + 1; else bad = bad + 1; end
        if (o_rise != 0 && $time - o_rise < shortest) shortest = $time - o_rise;
        o_fall = $time;
    end
    always @(posedge on) begin o_fall = $time; src = 0; partial = clk_o; end
endmodule
