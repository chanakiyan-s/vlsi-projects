// Pipelined multiplier: accepts one operation per clock, result after 3 clocks.
module mul_unit #(parameter TW = 4) (
    input  wire          clk,
    input  wire          rst,
    input  wire          start,
    output wire          ready,
    input  wire [1:0]    op,        // funct3[1:0]: MUL, MULH, MULHSU, MULHU
    input  wire [31:0]   a,
    input  wire [31:0]   b,
    input  wire [TW-1:0] tag,
    // squash
    input  wire          flush,
    input  wire          kill,
    input  wire [TW-1:0] kill_tag,
    input  wire [TW-1:0] head,
    // result
    output wire          out_valid,
    output wire [TW-1:0] out_tag,
    output wire [31:0]   out_data,
    input  wire          out_take
);
    reg v1, v2, v3;
    reg [TW-1:0] t1, t2, t3;
    reg signed [32:0] a1, b1;
    reg h1, h2;
    reg [63:0] p2;
    reg [31:0] r3;
    // A stage moves on when the next one is free or moves on itself
    wire en3 = ~v3 | out_take;
    wire en2 = ~v2 | en3;
    wire en1 = ~v1 | en2;
    assign ready = en1;
    // "Younger than the branch": compare distances from the oldest instruction, not raw tags
    wire [TW-1:0] ka = kill_tag - head;
    wire [TW-1:0] d0 = tag - head, d1 = t1 - head, d2 = t2 - head, d3 = t3 - head;
    wire x0 = flush | (kill & (d0 > ka));
    wire x1 = flush | (kill & (d1 > ka));
    wire x2 = flush | (kill & (d2 > ka));
    wire x3 = flush | (kill & (d3 > ka));
    wire signed [65:0] prod = a1 * b1;

    always @(posedge clk) begin
        if (rst) begin
            v1 <= 1'b0; v2 <= 1'b0; v3 <= 1'b0;
        end else begin
            if (en1) v1 <= start & ~x0; else v1 <= v1 & ~x1;
            if (en2) v2 <= v1 & ~x1;    else v2 <= v2 & ~x2;
            if (en3) v3 <= v2 & ~x2;    else v3 <= v3 & ~x3;
        end
        if (en1) begin
            t1 <= tag; h1 <= (op != 2'd0);
            a1 <= {a[31] & (op != 2'd3), a};
            b1 <= {b[31] & ~op[1], b};
        end
        if (en2) begin t2 <= t1; h2 <= h1; p2 <= prod[63:0]; end
        if (en3) begin t3 <= t2; r3 <= h2 ? p2[63:32] : p2[31:0]; end
    end
    assign out_valid = v3;
    assign out_tag   = t3;
    assign out_data  = r3;
endmodule
