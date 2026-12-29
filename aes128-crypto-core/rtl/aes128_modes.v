// AES-128 with ECB, CBC and CTR modes (NIST SP 800-38A) around aes128_core.
//
//   mode 0 ECB : out = E(in)            or  D(in)
//   mode 1 CBC : out = E(in ^ chain)    or  D(in) ^ chain ; chain = last ciphertext
//   mode 2 CTR : out = in ^ E(counter)  ; counter + 1 for every block
//   mode 3     : same as ECB
//
// Order of use: load a key, load a configuration (mode, direction, IV) at the
// start of each message, then stream 128-bit blocks. key and cfg wait until the
// block in progress has left, and block new data while they wait.
//
// in_ready depends combinationally on out_ready, key_valid and cfg_valid.
module aes128_modes #(
    parameter COMPOSITE = 1,
    parameter DECRYPT   = 1     // 0: encrypt-only core. CTR still works both ways
) (
    input  wire         clk,
    input  wire         rst_n,
    input  wire         zeroize,

    input  wire         key_valid,
    output wire         key_ready,
    input  wire [127:0] key,

    input  wire         cfg_valid,
    output wire         cfg_ready,
    input  wire [1:0]   cfg_mode,
    input  wire         cfg_decrypt,
    input  wire [127:0] cfg_iv,         // CBC: IV, CTR: first counter block

    input  wire         in_valid,
    output wire         in_ready,
    input  wire [127:0] in_data,

    output wire         out_valid,
    input  wire         out_ready,
    output wire [127:0] out_data
);
    localparam [1:0] CBC = 2'd1, CTR = 2'd2;

    reg [1:0]   mode;
    reg         decrypt;
    reg [127:0] chain;          // CBC: previous ciphertext, CTR: counter
    reg [127:0] hold;           // input block, needed again at the output

    // CTR counter + 1, done 16 bits per clock while the cipher is busy. The
    // chain register rotates by 16 bits, so only its lowest digit needs an adder.
    // After 8 clocks every digit is back in place. The next block cannot be
    // accepted before clock 11, so this costs no speed, and it avoids a 128-bit
    // carry chain in a single clock.
    reg         inc_busy, inc_carry;
    reg [2:0]   inc_step;
    wire [16:0] inc_digit = {1'b0, chain[15:0]} + {16'h0, inc_carry};

    wire is_cbc     = (mode == CBC);
    wire is_ctr     = (mode == CTR);
    wire is_cbc_dec = is_cbc && decrypt && (DECRYPT != 0);
    wire is_cbc_enc = is_cbc && !is_cbc_dec;

    wire         core_in_ready, core_idle;
    wire [127:0] core_out;
    wire         take = in_valid && in_ready;
    wire         give = out_valid && out_ready;

    assign cfg_ready = core_idle && !zeroize;
    assign in_ready  = core_in_ready && !cfg_valid;

    // The next CBC block can enter in the clock its predecessor leaves. The
    // chain register is not updated yet then, so the ciphertext is forwarded.
    wire [127:0] chain_now = give ? core_out : chain;
    wire [127:0] core_in   = is_ctr     ? chain :
                             is_cbc_enc ? in_data ^ chain_now : in_data;

    aes128_core #(.COMPOSITE(COMPOSITE), .DECRYPT(DECRYPT)) u_core (
        .clk(clk), .rst_n(rst_n), .zeroize(zeroize),
        .key_valid(key_valid), .key_ready(key_ready), .key(key),
        .in_valid(in_valid && !cfg_valid), .in_ready(core_in_ready),
        .in_decrypt(decrypt && !is_ctr),        // CTR always encrypts the counter
        .in_data(core_in),
        .out_valid(out_valid), .out_ready(out_ready), .out_data(core_out),
        .idle(core_idle));

    wire [127:0] mask = is_ctr ? hold : is_cbc_dec ? chain : 128'h0;
    assign out_data = out_valid ? (core_out ^ mask) : 128'h0;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            mode <= 2'd0;  decrypt <= 1'b0;  chain <= 128'h0;  hold <= 128'h0;
            inc_busy <= 1'b0;  inc_carry <= 1'b0;  inc_step <= 3'd0;
        end else if (zeroize) begin
            mode <= 2'd0;  decrypt <= 1'b0;  chain <= 128'h0;  hold <= 128'h0;
            inc_busy <= 1'b0;  inc_carry <= 1'b0;  inc_step <= 3'd0;
        end else if (cfg_valid && cfg_ready) begin
            mode    <= cfg_mode;
            decrypt <= cfg_decrypt;
            chain   <= cfg_iv;
        end else begin
            if (take)
                hold <= in_data;
            if (give && is_cbc)
                chain <= is_cbc_dec ? hold : core_out;
            if (take && is_ctr) begin
                inc_busy  <= 1'b1;
                inc_carry <= 1'b1;
                inc_step  <= 3'd0;
            end else if (inc_busy) begin
                chain     <= {inc_digit[15:0], chain[127:16]};
                inc_carry <= inc_digit[16];
                inc_step  <= inc_step + 3'd1;
                inc_busy  <= (inc_step != 3'd7);
            end
        end
    end
endmodule
