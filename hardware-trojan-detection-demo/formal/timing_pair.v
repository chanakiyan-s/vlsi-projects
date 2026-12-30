// "Non-interference" of the timing: two copies of a core get the same handshake signals,
// but different keys and data. If the two ever differ in ready or valid, then the timing
// depends on a secret. No specification of the cipher is needed.
module timing_pair (
    input wire clk, input wire rst_n, input wire in_valid, input wire out_ready,
    input wire [79:0] key_a, key_b, input wire [63:0] pt_a, pt_b
);
    wire ra, rb, va, vb; wire [63:0] ca, cb;
    present80_infected a (.clk(clk), .rst_n(rst_n), .in_valid(in_valid), .in_ready(ra), .in_key(key_a), .in_pt(pt_a),
                          .out_valid(va), .out_ready(out_ready), .out_ct(ca));
    present80_infected b (.clk(clk), .rst_n(rst_n), .in_valid(in_valid), .in_ready(rb), .in_key(key_b), .in_pt(pt_b),
                          .out_valid(vb), .out_ready(out_ready), .out_ct(cb));
    always @(*) assert (ra == rb && va == vb);
endmodule
