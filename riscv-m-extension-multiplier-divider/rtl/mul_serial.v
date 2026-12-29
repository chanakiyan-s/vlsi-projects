`timescale 1ns/1ps
// Multiplier, small versions: one adder, used again and again.
//   BOOTH = 0 : radix-2 shift and add, 1 bit of b per clock, XLEN steps
//   BOOTH = 1 : radix-4 Booth, 2 bits of b per clock, XLEN/2 + 1 steps
//
// {p, q} is one long shift register. q starts as b. Each step looks at the lowest
// bits of q, adds a multiple of a to p, then shifts right. Used bits of b leave on the
// right while finished bits of the product enter q from the left.
// a and a_signed / b_signed must stay stable from start to done.
module mul_serial #(parameter XLEN = 32, parameter BOOTH = 1) (
    input  wire            clk,
    input  wire            rst_n,
    input  wire            start,
    input  wire            kill,
    input  wire [XLEN-1:0] a,
    input  wire [XLEN-1:0] b,
    input  wire            a_signed,
    input  wire            b_signed,
    output wire            busy,
    output wire            done,      // the result is ready after this clock edge
    output wire [XLEN-1:0] hi,
    output wire [XLEN-1:0] lo
);
    localparam STEPS = (BOOTH != 0) ? XLEN/2 + 1 : XLEN;
    localparam CW    = $clog2(STEPS + 1);

    reg                run;
    reg [CW-1:0]       cnt;                 // steps left
    reg signed [XLEN:0] p;
    wire signed [XLEN:0] xa = {a_signed & a[XLEN-1], a};
    wire               last = (cnt == {{CW-1{1'b0}}, 1'b1});

    assign busy = run;
    assign done = run & last & ~kill;

    always @(posedge clk or negedge rst_n)
        if (!rst_n)     begin run <= 1'b0; cnt <= {CW{1'b0}}; end
        else if (kill)  run <= 1'b0;
        else if (start) begin run <= 1'b1; cnt <= STEPS[CW-1:0]; end
        else if (run)   begin run <= ~last; cnt <= cnt - 1'b1; end

    generate if (BOOTH != 0) begin : g_booth
        // q has two extra bits so that an unsigned b keeps a 0 on top, and one bit
        // on the right that remembers the last bit shifted out
        reg [XLEN+1:0] q;
        reg            prev;
        reg signed [XLEN+2:0] addend;
        wire signed [XLEN+2:0] m = {{2{xa[XLEN]}}, xa};
        always @(*)
            case ({q[1:0], prev})
                3'b001, 3'b010: addend = m;
                3'b011:         addend = m <<< 1;
                3'b100:         addend = -(m <<< 1);
                3'b101, 3'b110: addend = -m;
                default:        addend = {XLEN+3{1'b0}};
            endcase
        wire signed [XLEN+2:0] sum = {{2{p[XLEN]}}, p} + addend;

        always @(posedge clk or negedge rst_n)
            if (!rst_n)     begin p <= {XLEN+1{1'b0}}; q <= {XLEN+2{1'b0}}; prev <= 1'b0; end
            else if (start) begin p <= {XLEN+1{1'b0}}; q <= {{2{b_signed & b[XLEN-1]}}, b}; prev <= 1'b0; end
            else if (run)   begin p <= sum[XLEN+2:2];  q <= {sum[1:0], q[XLEN+1:2]}; prev <= q[1]; end

        assign lo = q[XLEN-1:0];
        assign hi = {p[XLEN-3:0], q[XLEN+1:XLEN]};
    end else begin : g_radix2
        // the top bit of a signed b has a negative weight: subtract in the last step
        reg [XLEN-1:0] q;
        wire signed [XLEN+1:0] m   = {xa[XLEN], xa};
        wire signed [XLEN+1:0] pe  = {p[XLEN], p};
        wire signed [XLEN+1:0] sum = !q[0] ? pe : (last & b_signed) ? pe - m : pe + m;

        always @(posedge clk or negedge rst_n)
            if (!rst_n)     begin p <= {XLEN+1{1'b0}}; q <= {XLEN{1'b0}}; end
            else if (start) begin p <= {XLEN+1{1'b0}}; q <= b; end
            else if (run)   begin p <= sum[XLEN+1:1];  q <= {sum[0], q[XLEN-1:1]}; end

        assign lo = q;
        assign hi = p[XLEN-1:0];
    end endgenerate
endmodule
