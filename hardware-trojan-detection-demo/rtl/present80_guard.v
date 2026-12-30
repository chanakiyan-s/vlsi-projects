// Runtime guard for an UNTRUSTED PRESENT-80 core. It sits between the user (u_)
// and the core (c_) and lets nothing out that it has not checked itself.
//
//   1. timing : the core must answer exactly 31 clocks after it took the block,
//               and must be ready and silent when it is idle
//   2. data   : the guard DECRYPTS the ciphertext with its own hardware and
//               compares the result with the plaintext it kept
//
// Decryption needs the last round key. The guard computes it while the core
// encrypts, so that costs no extra time. A block takes 64 clocks instead of 31.
//
// On any violation the guard locks until reset: outputs 0, copies of key and
// data erased, and the reason is held on `alarm`.
module present80_guard (
    input  wire        clk,
    input  wire        rst_n,

    input  wire        u_in_valid,
    output wire        u_in_ready,
    input  wire [79:0] u_in_key,
    input  wire [63:0] u_in_pt,
    output wire        u_out_valid,
    input  wire        u_out_ready,
    output wire [63:0] u_out_ct,

    output wire        c_in_valid,
    input  wire        c_in_ready,
    output wire [79:0] c_in_key,
    output wire [63:0] c_in_pt,
    input  wire        c_out_valid,
    output wire        c_out_ready,
    input  wire [63:0] c_out_ct,

    output reg  [2:0]  alarm        // [0] wrong data, [1] wrong timing, [2] idle core not quiet
);
    localparam [2:0] IDLE = 3'd0, WAIT = 3'd1, CHECK = 3'd2, SEND = 3'd3, LOCK = 3'd4;

    reg [2:0]  fsm;
    reg [4:0]  cnt;             // WAIT: 1..31 then 0, CHECK: 31 down to 0
    reg [63:0] pt, ct, dec;
    reg [79:0] rk;

    // ---- key schedule, forwards in WAIT and backwards in CHECK ----
    wire [79:0] rot_f = {rk[18:0], rk[79:19]};
    wire [3:0]  top_f, top_b;
    present_sbox     u_kf (.a(rot_f[76]), .b(rot_f[77]), .c(rot_f[78]), .d(rot_f[79]),
                           .y0(top_f[0]), .y1(top_f[1]), .y2(top_f[2]), .y3(top_f[3]));
    wire [79:0] rk_f  = {top_f, rot_f[75:20], rot_f[19:15] ^ cnt, rot_f[14:0]};
    present_sbox_inv u_kb (.a(rk[76]), .b(rk[77]), .c(rk[78]), .d(rk[79]),
                           .y0(top_b[0]), .y1(top_b[1]), .y2(top_b[2]), .y3(top_b[3]));
    wire [79:0] unmix = {top_b, rk[75:20], rk[19:15] ^ cnt, rk[14:0]};
    wire [79:0] rk_b  = {unmix[60:0], unmix[79:61]};

    // ---- one decryption round: permute back, inverse S-boxes, add round key ----
    // (the permutation is undone by reading the state as four 16-bit slices)
    wire [15:0] s0, s1, s2, s3;
    present_sbox_inv #(.N(16)) u_layer (.a(dec[15:0]), .b(dec[31:16]), .c(dec[47:32]), .d(dec[63:48]),
        .y0(s0), .y1(s1), .y2(s2), .y3(s3));
    reg  [63:0] unsub;
    integer i;
    always @(*)
        for (i = 0; i < 16; i = i + 1)
            unsub[4*i +: 4] = {s3[i], s2[i], s1[i], s0[i]};

    wire idle      = (fsm == IDLE);
    wire due       = (fsm == WAIT) && (cnt == 5'd0);     // the answer must come now
    wire bad_idle  = idle && (!c_in_ready || c_out_valid);
    wire bad_time  = (fsm == WAIT) && (c_out_valid != due);
    wire bad_data  = (fsm == CHECK) && (cnt == 5'd0) && (dec != pt);
    wire violation = bad_idle || bad_time || bad_data;

    assign u_in_ready  = idle;
    assign u_out_valid = (fsm == SEND);
    assign u_out_ct    = u_out_valid ? ct : 64'h0;

    // the core sees a key only in the clock in which it takes a block
    assign c_in_valid  = idle && u_in_valid;
    assign c_in_key    = c_in_valid ? u_in_key : 80'h0;
    assign c_in_pt     = c_in_valid ? u_in_pt  : 64'h0;
    assign c_out_ready = due;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            fsm <= IDLE;  cnt <= 5'd0;  alarm <= 3'd0;
            pt  <= 64'h0; ct  <= 64'h0; dec <= 64'h0; rk <= 80'h0;
        end else if (violation) begin
            fsm <= LOCK;  cnt <= 5'd0;  alarm <= {bad_idle, bad_time, bad_data};
            pt  <= 64'h0; ct  <= 64'h0; dec <= 64'h0; rk <= 80'h0;
        end else begin
            case (fsm)
                IDLE: if (u_in_valid) begin
                    fsm <= WAIT;
                    cnt <= 5'd1;
                    pt  <= u_in_pt;
                    rk  <= u_in_key;
                end
                WAIT: if (due) begin
                    fsm <= CHECK;
                    cnt <= 5'd31;
                    ct  <= c_out_ct;
                    dec <= c_out_ct ^ rk[79:16];
                end else begin
                    cnt <= cnt + 5'd1;          // 31 wraps to 0
                    rk  <= rk_f;
                end
                CHECK: if (cnt == 5'd0) begin
                    fsm <= SEND;
                end else begin
                    cnt <= cnt - 5'd1;
                    rk  <= rk_b;
                    dec <= unsub ^ rk_b[79:16];
                end
                SEND: if (u_out_ready) fsm <= IDLE;
                default: fsm <= LOCK;
            endcase
        end
    end
endmodule
