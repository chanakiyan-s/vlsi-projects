// SHA-256 / SHA-224 compression core: one 512-bit block in, digest out after
// the last block of a message.
//
// UNROLL  : rounds per clock, 1, 2 or 4. A block takes 64/UNROLL + 1 clocks.
// PRECOMP : 1 = add W + K (and h, when it is already known) one clock early and
//           keep the result in a register. Same clock count, shorter path.
// CSA     : 1 = carry-save adders inside each round.
module sha256_core #(
    parameter UNROLL  = 1,
    parameter PRECOMP = 1,
    parameter CSA     = 1
) (
    input  wire         clk,
    input  wire         rst_n,
    input  wire         clear,        // drop everything and wipe all registers
    // Block input
    input  wire         blk_valid,
    output wire         blk_ready,
    input  wire [511:0] blk_data,     // first message word in the top bits
    input  wire         blk_first,    // first block of a message
    input  wire         blk_last,     // last block of a message
    input  wire         blk_sha224,   // read together with blk_first
    // Digest output
    output wire         dig_valid,
    input  wire         dig_ready,
    output wire [255:0] digest,
    output wire         dig_sha224
);
    localparam [255:0] IV256 =
        256'h6a09e667_bb67ae85_3c6ef372_a54ff53a_510e527f_9b05688c_1f83d9ab_5be0cd19;
    localparam [255:0] IV224 =
        256'hc1059ed8_367cd507_3070dd17_f70e5939_ffc00b31_68581511_64f98fa7_befa4fa4;

    localparam [1:0] IDLE = 2'd0, ROUNDS = 2'd1, ADD = 2'd2, DONE = 2'd3;
    localparam [6:0] STEP   = UNROLL[6:0];
    localparam [6:0] LAST_T = 7'd64 - STEP;

    reg [1:0]   fsm;
    reg [5:0]   t;           // number of the first round done in this clock
    reg [511:0] w;           // 16-word window of the schedule, W[t] in the top bits
    reg [255:0] s;           // working variables a..h
    reg [255:0] hash;        // chaining value H0..H7
    reg         last_q, sha224_q;

    // ------------------------------------------------------------ control
    // A block may enter while idle, while the one before it is being added to
    // the hash, or in the clock the finished digest leaves.
    assign blk_ready = (fsm == IDLE) || (fsm == ADD && !last_q) ||
                       (fsm == DONE && dig_ready);
    wire load = blk_valid && blk_ready;

    // ------------------------------------------------------------ hash update
    wire [255:0] hash_sum;
    genvar i;
    generate
        for (i = 0; i < 8; i = i + 1) begin : g_hash
            assign hash_sum[32*i +: 32] = hash[32*i +: 32] + s[32*i +: 32];
        end
    endgenerate
    wire [255:0] chain = blk_first ? (blk_sha224 ? IV224 : IV256)
                                   : (fsm == ADD) ? hash_sum : hash;

    // ------------------------------------------------------------ message schedule
    // ext holds W[t] .. W[t+15+UNROLL], oldest first
    wire [31:0] ext [0:15+UNROLL] /* verilator split_var */;
    generate
        for (i = 0; i < 16; i = i + 1) begin : g_window
            assign ext[i] = w[511 - 32*i -: 32];
        end
        for (i = 0; i < UNROLL; i = i + 1) begin : g_sched
            wire [31:0] p = ext[i+1];
            wire [31:0] q = ext[i+14];
            wire [31:0] sig0 = {p[6:0], p[31:7]} ^ {p[17:0], p[31:18]} ^ {3'b0, p[31:3]};
            wire [31:0] sig1 = {q[16:0], q[31:17]} ^ {q[18:0], q[31:19]} ^ {10'b0, q[31:10]};
            assign ext[i+16] = sig1 + ext[i+9] + sig0 + ext[i];
        end
    endgenerate
    // The window moves up by UNROLL words, the new words enter at the bottom
    wire [32*UNROLL-1:0] w_new;
    generate
        for (i = 0; i < UNROLL; i = i + 1) begin : g_new
            assign w_new[32*(UNROLL-1-i) +: 32] = ext[i+16];
        end
    endgenerate
    wire [511:0] w_next = {w[511-32*UNROLL:0], w_new};

    // ------------------------------------------------------------ rounds
    // With PRECOMP the constants are looked up for the NEXT clock.
    wire [5:0] t_next = (load || t == LAST_T[5:0]) ? 6'd0 : t + STEP[5:0];
    wire [5:0] t_k    = (PRECOMP != 0) ? t_next : t;

    wire [255:0] v [0:UNROLL];
    assign v[0] = s;
    generate
        for (i = 0; i < UNROLL; i = i + 1) begin : g_round
            localparam [5:0] OFFSET = i;
            wire [31:0] k, x, y;
            sha256_k u_k (.t(t_k | OFFSET), .k(k));

            if (PRECOMP == 0) begin : g_direct
                if (CSA != 0) begin : g_c
                    wire [31:0] m = (k & ext[i]) | (v[i][31:0] & (k | ext[i]));
                    assign x = k ^ ext[i] ^ v[i][31:0];
                    assign y = {m[30:0], 1'b0};
                end else begin : g_p
                    assign x = k + ext[i];
                    assign y = v[i][31:0];
                end
            end else if (UNROLL <= 2) begin : g_early
                // kw = h + K + W for the next clock. The h of that round is a
                // word of s that only shifts on the way there, so it is known.
                // First block: h is a constant word of the initial hash value.
                localparam [31:0] K0 = (i == 0) ? 32'h428a2f98 : 32'h71374491;
                localparam [31:0] FIRST256 = K0 + IV256[32*i +: 32];
                localparam [31:0] FIRST224 = K0 + IV224[32*i +: 32];
                reg  [31:0] kw;
                // In the last round there is no next W. kw then prepares the next
                // block instead: K[i] + (hash word + its final h), all but the
                // message word, so that loading a block needs only one adder.
                wire        final_t = (t == LAST_T[5:0]);
                wire [31:0] third   = final_t ? hash[32*i +: 32] : ext[i+UNROLL];
                wire [31:0] base    = !blk_first ? kw : blk_sha224 ? FIRST224 : FIRST256;
                always @(posedge clk or negedge rst_n) begin
                    if (!rst_n)             kw <= 32'd0;
                    else if (clear)         kw <= 32'd0;
                    else if (load)          kw <= blk_data[511 - 32*i -: 32] + base;
                    else if (fsm == ROUNDS) kw <= third + k + s[32*(i+UNROLL) +: 32];
                end
                assign x = kw;
                assign y = 32'd0;
            end else begin : g_early_kw
                // Four rounds per clock: h is computed in this same clock, so
                // only W + K can be prepared
                reg  [31:0] kw;
                wire [31:0] w_early = load ? blk_data[511 - 32*i -: 32] : ext[i+UNROLL];
                always @(posedge clk or negedge rst_n) begin
                    if (!rst_n)                     kw <= 32'd0;
                    else if (clear)                 kw <= 32'd0;
                    else if (load || fsm == ROUNDS) kw <= w_early + k;
                end
                assign x = kw;
                assign y = v[i][31:0];
            end

            sha256_round #(.CSA(CSA)) u_round (.s_in(v[i]), .x(x), .y(y), .s_out(v[i+1]));
        end
    endgenerate

    // ------------------------------------------------------------ registers
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            fsm <= IDLE;  t <= 6'd0;  last_q <= 1'b0;  sha224_q <= 1'b0;
            w <= 512'd0;  s <= 256'd0;  hash <= 256'd0;
        end else if (clear) begin
            fsm <= IDLE;  t <= 6'd0;  last_q <= 1'b0;  sha224_q <= 1'b0;
            w <= 512'd0;  s <= 256'd0;  hash <= 256'd0;
        end else begin
            case (fsm)
                ROUNDS: begin
                    s <= v[UNROLL];
                    w <= w_next;
                    t <= t_next;
                    if (t == LAST_T[5:0]) fsm <= ADD;
                end
                ADD: begin
                    hash <= hash_sum;
                    fsm  <= last_q ? DONE : IDLE;
                end
                DONE: if (dig_ready) fsm <= IDLE;
                default: ;
            endcase
            if (load) begin              // overrides the lines above
                fsm    <= ROUNDS;
                t      <= 6'd0;
                w      <= blk_data;
                s      <= chain;
                hash   <= chain;
                last_q <= blk_last;
                if (blk_first) sha224_q <= blk_sha224;
            end
        end
    end

    // The digest is hidden until it is complete. SHA-224 drops the last word.
    assign dig_valid  = (fsm == DONE);
    assign dig_sha224 = sha224_q;
    assign digest     = dig_valid ? {hash[255:32], sha224_q ? 32'd0 : hash[31:0]} : 256'd0;
endmodule
