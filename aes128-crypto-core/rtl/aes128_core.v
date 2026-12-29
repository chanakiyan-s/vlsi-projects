// AES-128 block cipher core: one round per clock, encrypt and decrypt.
//
// Round keys are never stored as a table. The key register steps forwards
// (encrypt) or backwards (decrypt) next to the data. Only the first and the last
// round key are kept, because those are the two starting points.
//
//   key load   : 10 clocks once per key (to reach the last round key)
//   one block  : accepted at clock 0, out_valid after clock 10
//   back to back: a new block is accepted in the clock the old one leaves,
//                so 11 clocks per block
//
// Security behaviour: the running time never depends on key or data, out_data
// is 0 until the block is finished (half-done rounds would leak the key), and
// zeroize clears every key and data register in one clock.
module aes128_core #(
    parameter COMPOSITE = 1,    // S-box: 1 = composite field, 0 = table
    parameter DECRYPT   = 1     // 0 removes the decrypt hardware (in_decrypt is ignored)
) (
    input  wire         clk,
    input  wire         rst_n,          // asynchronous, active low
    input  wire         zeroize,        // synchronous, wins over everything

    input  wire         key_valid,      // waits until the core is empty
    output wire         key_ready,
    input  wire [127:0] key,

    input  wire         in_valid,
    output wire         in_ready,
    input  wire         in_decrypt,
    input  wire [127:0] in_data,

    output wire         out_valid,
    input  wire         out_ready,
    output wire [127:0] out_data,
    output wire         idle            // nothing running and nothing waiting
);
    localparam [1:0] IDLE = 2'd0, EXPAND = 2'd1, RUN = 2'd2, DONE = 2'd3;

    reg [1:0]   fsm;
    reg [3:0]   round;          // 1..10: the round being computed in this clock
    reg         key_ok, dec_q;
    reg [127:0] state, rk, rk_first, rk_last;

    assign idle      = (fsm == IDLE);
    assign out_valid = (fsm == DONE);
    assign out_data  = out_valid ? state : 128'h0;
    assign key_ready = idle && !zeroize;
    // A waiting key blocks new data, so a busy data stream cannot starve it.
    assign in_ready  = key_ok && !key_valid && !zeroize && (idle || (out_valid && out_ready));

    wire take_key = key_valid && key_ready;
    wire take     = in_valid && in_ready;
    wire dec_in   = (DECRYPT != 0) && in_decrypt;
    wire dec      = (DECRYPT != 0) && dec_q;
    wire back     = dec && (fsm == RUN);
    wire last     = (round == 4'd10);

    // Rcon[i] = x^(i-1) in GF(2^8)
    function [7:0] rcon(input [3:0] i);
        case (i)
            4'd1: rcon = 8'h01;  4'd2: rcon = 8'h02;  4'd3: rcon = 8'h04;  4'd4: rcon = 8'h08;
            4'd5: rcon = 8'h10;  4'd6: rcon = 8'h20;  4'd7: rcon = 8'h40;  4'd8: rcon = 8'h80;
            4'd9: rcon = 8'h1B;  4'd10: rcon = 8'h36;
            default: rcon = 8'h00;
        endcase
    endfunction

    wire [127:0] rk_next, state_next;
    aes_key_step #(.COMPOSITE(COMPOSITE)) u_key (
        .back(back), .rcon(rcon(back ? 4'd11 - round : round)), .key(rk), .next(rk_next));
    aes_round #(.COMPOSITE(COMPOSITE)) u_round (
        .dec(dec), .last(last), .s(state), .round_key(rk_next), .next(state_next));

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            fsm <= IDLE;  round <= 4'd0;  key_ok <= 1'b0;  dec_q <= 1'b0;
            state <= 128'h0;  rk <= 128'h0;  rk_first <= 128'h0;  rk_last <= 128'h0;
        end else if (zeroize) begin
            fsm <= IDLE;  round <= 4'd0;  key_ok <= 1'b0;  dec_q <= 1'b0;
            state <= 128'h0;  rk <= 128'h0;  rk_first <= 128'h0;  rk_last <= 128'h0;
        end else begin
            if (fsm == EXPAND || fsm == RUN) begin
                rk    <= rk_next;
                round <= round + 4'd1;
            end
            if (fsm == RUN)
                state <= state_next;
            if (fsm == EXPAND && last) begin
                rk_last <= rk_next;
                key_ok  <= 1'b1;
                fsm     <= IDLE;
            end
            if (fsm == RUN && last)
                fsm <= DONE;
            if (out_valid && out_ready)
                fsm <= IDLE;                    // overridden below if a block follows
            if (take_key) begin
                rk_first <= key;
                rk       <= key;
                key_ok   <= 1'b0;
                round    <= 4'd1;
                fsm      <= EXPAND;
            end
            if (take) begin
                dec_q <= dec_in;
                state <= in_data ^ (dec_in ? rk_last : rk_first);
                rk    <= dec_in ? rk_last : rk_first;
                round <= 4'd1;
                fsm   <= RUN;
            end
        end
    end
endmodule
