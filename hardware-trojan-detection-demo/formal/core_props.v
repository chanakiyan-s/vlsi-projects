    // Added to a COPY of the core (clean or infected) just before its `endmodule`.
    // A specification runs next to the core. f_ok = every register and every output is
    // what the specification says. No golden RTL is needed.
    `include "spec.vh"
    reg        s_busy = 0;              // a block is inside
    reg [4:0]  s_round = 0;             // 1..31 while rounds are left, 0 = finished
    reg [63:0] s_state = 0;
    reg [79:0] s_key = 0;
    wire s_valid = s_busy && (s_round == 0);
    wire s_ready = !s_busy || (s_valid && out_ready);
    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin s_busy <= 0; s_round <= 0; s_state <= 0; s_key <= 0; end
        else if (in_valid && s_ready) begin s_busy <= 1; s_round <= 1; s_state <= in_pt; s_key <= in_key; end
        else if (s_valid && out_ready) s_busy <= 0;
        else if (s_busy && !s_valid) begin
            s_state <= spec_round(s_state, s_key); s_key <= spec_key(s_key, s_round); s_round <= s_round + 1;
        end
    wire f_ok = (in_ready == s_ready) && (out_valid == s_valid)
             && (out_ct == (s_valid ? s_state ^ s_key[79:16] : 64'h0))
             && (round == s_round) && (state == s_state) && (rk == s_key)
             && (fsm == (!s_busy ? 2'd0 : s_valid ? 2'd2 : 2'd1));
    always @(*) assert (f_ok);
