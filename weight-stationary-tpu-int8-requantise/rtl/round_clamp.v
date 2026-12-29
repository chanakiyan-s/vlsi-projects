// out = clamp( round_half_to_even(prod / 2^shift) + zp, lo, hi ), in two clocks.
// The value is limited to 10 bits right after the shift, so the rounding adder and the zero point
// adder need 11 bits instead of 49.
module round_clamp (
    input  wire               clk,
    input  wire signed [47:0] prod,
    input  wire        [5:0]  shift,
    input  wire signed [7:0]  zp, lo, hi,
    output reg  signed [7:0]  out
);
    // One extra bit on the right keeps the first bit that is shifted out: exactly one half.
    wire signed [48:0] sh     = $signed({prod, 1'b0}) >>> shift;
    wire        [63:0] mask   = ~(64'hFFFF_FFFF_FFFF_FFFF << shift);          // the bits shifted out ...
    wire               sticky = |({{16{prod[47]}}, prod} & (mask >> 1));      // ... below the half bit
    wire signed [47:0] flr    = sh[48:1];
    wire               big    = (flr > 48'sd511) || (flr < -48'sd512);

    reg signed [9:0] q;
    reg              up;
    always @(posedge clk) begin
        q  <= !big ? flr[9:0] : flr[47] ? -10'sd512 : 10'sd511;
        up <= !big && sh[0] && (sticky || flr[0]);                            // half: go to the even number
    end

    wire signed [10:0] z = {q[9], q} + {{3{zp[7]}}, zp} + {10'd0, up};
    // $signed is needed: a concatenation is unsigned, and one unsigned operand makes the comparison unsigned
    always @(posedge clk)
        out <= (z < $signed({{3{lo[7]}}, lo})) ? lo : (z > $signed({{3{hi[7]}}, hi})) ? hi : z[7:0];
endmodule
