// PRESENT-80 encryption core, one round per clock. This is the TRUSTED design.
//
//   accepted at clock 0, 31 rounds, out_valid is high from clock 31 on
//   (counted in clock edges after the accepting edge). A new block can enter in
//   the clock the old one leaves: 32 clocks per block.
//
// out_ct is 0 until the block is finished. The latency never depends on the data.
module present80_core (
    input  wire        clk,
    input  wire        rst_n,       // asynchronous, active low
    input  wire        in_valid,
    output wire        in_ready,
    input  wire [79:0] in_key,
    input  wire [63:0] in_pt,
    output wire        out_valid,
    input  wire        out_ready,
    output wire [63:0] out_ct
);
    localparam [1:0] IDLE = 2'd0, RUN = 2'd1, DONE = 2'd2;

    reg [1:0]  fsm;
    reg [4:0]  round;
    reg [63:0] state;
    reg [79:0] rk;

    wire [63:0] state_next;
    wire [79:0] rk_next;
    present_round u_round (.state(state), .rk(rk), .round(round),
                           .state_next(state_next), .rk_next(rk_next));

    assign out_valid = (fsm == DONE);
    assign in_ready  = (fsm == IDLE) || (out_valid && out_ready);
    assign out_ct    = out_valid ? state ^ rk[79:16] : 64'h0;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            fsm   <= IDLE;
            round <= 5'd0;
            state <= 64'h0;
            rk    <= 80'h0;
        end else begin
            if (fsm == RUN) begin
                state <= state_next;
                rk    <= rk_next;
                round <= round + 5'd1;
                if (round == 5'd31) fsm <= DONE;
            end
            if (out_valid && out_ready) fsm <= IDLE;    // overridden if a block follows
            if (in_valid && in_ready) begin
                fsm   <= RUN;
                round <= 5'd1;
                state <= in_pt;
                rk    <= in_key;
            end
        end
    end
endmodule
