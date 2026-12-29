// IEEE 802.11 puncturing patterns. For each step ("phase") of the pattern this
// says which of the two coded bits is really sent.
//   rate 0: 1/2  A 1        B 1
//   rate 1: 2/3  A 11       B 10
//   rate 2: 3/4  A 110      B 101
//   rate 3: 5/6  A 11010    B 10101
module punct_pattern (
    input  wire [1:0] rate,
    input  wire [2:0] phase,
    output reg        keep_a,
    output reg        keep_b,
    output reg  [2:0] next_phase
);
    reg [4:0] pa, pb;                // bit 0 = phase 0
    reg [2:0] last_phase;
    always @* begin
        case (rate)
            2'd0:    begin pa = 5'b00001; pb = 5'b00001; last_phase = 3'd0; end
            2'd1:    begin pa = 5'b00011; pb = 5'b00001; last_phase = 3'd1; end
            2'd2:    begin pa = 5'b00011; pb = 5'b00101; last_phase = 3'd2; end
            default: begin pa = 5'b01011; pb = 5'b10101; last_phase = 3'd4; end
        endcase
        keep_a     = |(pa & (5'd1 << phase));
        keep_b     = |(pb & (5'd1 << phase));
        next_phase = (phase == last_phase) ? 3'd0 : phase + 3'd1;
    end
endmodule
