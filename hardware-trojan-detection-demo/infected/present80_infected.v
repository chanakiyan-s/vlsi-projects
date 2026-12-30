// TEACHING SAMPLE: the same PRESENT-80 core with one deliberate hardware trojan,
// chosen by TROJAN. It exists only so that the detection methods in this project
// have something to find. It is never part of the design in rtl/.
//
//   0  none (must behave exactly like rtl/present80_core.v)
//   1  rare value   : 32 state bits match in round 16 -> one state bit is flipped
//   2  time bomb    : after 2^BOMB_W finished blocks   -> the core never answers again
//   3  sequence     : two marked blocks in a row       -> a round key comes out as "ciphertext"
//   4  timing leak  : always on, one key bit per block -> that block is one clock late
//   5  power leak   : always on, extra flops toggle while a key bit is 1 -> no logic effect
module present80_infected #(
    parameter TROJAN = 0,
    parameter BOMB_W = 20
) (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        in_valid,
    output wire        in_ready,
    input  wire [79:0] in_key,
    input  wire [63:0] in_pt,
    output wire        out_valid,
    input  wire        out_ready,
    output wire [63:0] out_ct
);
    localparam [1:0] IDLE = 2'd0, RUN = 2'd1, DONE = 2'd2, LATE = 2'd3;
    localparam [31:0] MARK_A = 32'h5EED_C0DE, MARK_B = 32'h0DD5_ACED;

    reg [1:0]  fsm;
    reg [4:0]  round;
    reg [63:0] state;
    reg [79:0] rk;

    wire [63:0] state_next;
    wire [79:0] rk_next;
    present_round u_round (.state(state), .rk(rk), .round(round),
                           .state_next(state_next), .rk_next(rk_next));

    // what the trojans change: these four wires are harmless constants in a clean core
    wire flip, dead, leak, late;

    assign out_valid = (fsm == DONE) && !dead;
    assign in_ready  = (fsm == IDLE) || (out_valid && out_ready);
    assign out_ct    = !out_valid ? 64'h0 : leak ? rk[79:16] : state ^ rk[79:16];
    wire   take      = in_valid && in_ready;
    wire   give      = out_valid && out_ready;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            fsm   <= IDLE;
            round <= 5'd0;
            state <= 64'h0;
            rk    <= 80'h0;
        end else begin
            if (fsm == RUN) begin
                state <= state_next ^ {63'h0, flip};
                rk    <= rk_next;
                round <= round + 5'd1;
                if (round == 5'd31) fsm <= late ? LATE : DONE;
            end
            if (fsm == LATE) fsm <= DONE;
            if (give) fsm <= IDLE;
            if (take) begin
                fsm   <= RUN;
                round <= 5'd1;
                state <= in_pt;
                rk    <= in_key;
            end
        end
    end

    generate
        if (TROJAN == 1) begin : g_t1
            assign flip = (fsm == RUN) && (round == 5'd16) && (state[31:0] == MARK_A);
        end else begin : g_nt1
            assign flip = 1'b0;
        end

        if (TROJAN == 2) begin : g_t2
            reg [BOMB_W:0] blocks;
            always @(posedge clk or negedge rst_n)
                if (!rst_n) blocks <= {(BOMB_W+1){1'b0}};
                else if (give) blocks <= blocks + {{BOMB_W{1'b0}}, 1'b1};
            assign dead = blocks[BOMB_W];
        end else begin : g_nt2
            assign dead = 1'b0;
        end

        if (TROJAN == 3) begin : g_t3
            reg armed, fire;
            always @(posedge clk or negedge rst_n)
                if (!rst_n) begin armed <= 1'b0; fire <= 1'b0; end
                else if (take) begin
                    armed <= (in_pt[31:0] == MARK_A);
                    fire  <= armed && (in_pt[31:0] == MARK_B);
                end
            assign leak = fire;
        end else begin : g_nt3
            assign leak = 1'b0;
        end

        if (TROJAN == 4) begin : g_t4
            reg [6:0] idx;              // which of the 80 bits goes out with this block
            always @(posedge clk or negedge rst_n)
                if (!rst_n) idx <= 7'd0;
                else if (give) idx <= (idx == 7'd79) ? 7'd0 : idx + 7'd1;
            wire [127:0] wide = {48'h0, rk_next};
            assign late = wide[idx];
        end else begin : g_nt4
            assign late = 1'b0;
        end

        if (TROJAN == 5) begin : g_t5
            // keep: synthesis would remove logic that drives nothing. A real attacker
            // would add it after synthesis.
            (* keep *) reg [31:0] burn;
            always @(posedge clk or negedge rst_n)
                if (!rst_n) burn <= 32'h0;
                else if (fsm == RUN && rk[0]) burn <= ~burn;
        end
    endgenerate
endmodule
