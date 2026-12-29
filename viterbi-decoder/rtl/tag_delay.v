// Delays the {valid, last} tags by N steps in a small circular RAM, to match
// the survivor memory.
module tag_delay #(
    parameter N = 251
) (
    input  wire       clk,
    input  wire       rst_n,
    input  wire       en,
    input  wire [1:0] d,
    output wire [1:0] q
);
    localparam AW = $clog2(N);
    reg [1:0]    mem [0:N-1];
    reg [AW-1:0] ptr;
    reg          wrapped, ok;        // RAM has no reset: ignore it until filled
    reg [1:0]    q_r;
    assign q = ok ? q_r : 2'b00;
    always @(posedge clk)
        if (en) begin
            q_r      <= mem[ptr];
            mem[ptr] <= d;
        end
    always @(posedge clk)
        if (!rst_n) begin
            ptr     <= {AW{1'b0}};
            wrapped <= 1'b0;
            ok      <= 1'b0;
        end else if (en) begin
            ptr <= (ptr == AW'(N - 1)) ? {AW{1'b0}} : ptr + 1'b1;
            ok  <= wrapped;
            if (ptr == AW'(N - 1)) wrapped <= 1'b1;
        end
endmodule
