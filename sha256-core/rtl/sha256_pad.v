// Message padding (FIPS 180-4, section 5.1.1).
//
// Collects 32-bit words into 512-bit blocks and adds the ending every message
// needs: a single 1 bit, zeros, and the message length in bits (64 bits wide).
module sha256_pad (
    input  wire         clk,
    input  wire         rst_n,
    input  wire         clear,
    // Message input, first byte in in_data[31:24]
    input  wire         in_valid,
    output wire         in_ready,
    input  wire [31:0]  in_data,
    input  wire [3:0]   in_keep,      // valid bytes of the last word: F, E, C, 8 or 0
    input  wire         in_last,
    input  wire         in_sha224,    // read with the first word of a message
    // Block output
    output wire         blk_valid,
    input  wire         blk_ready,
    output wire [511:0] blk_data,
    output reg          blk_first,
    output reg          blk_last,
    output reg          blk_sha224
);
    localparam [1:0] DATA = 2'd0, ONE = 2'd1, ZERO = 2'd2, LEN = 2'd3;

    reg [1:0]   st;          // what the next word of the block will be
    reg [4:0]   cnt;         // words in the buffer, 16 = full
    reg [511:0] buffer;
    reg [54:0]  blocks;      // complete 64-byte blocks of message data so far
    reg [5:0]   tail;        // message bytes in the last, incomplete block
    reg         start;       // the next data word starts a message

    wire full = cnt[4];
    assign in_ready  = (st == DATA) && !full;      // depends on registers only
    assign blk_valid = full;
    assign blk_data  = buffer;

    wire take = in_valid && in_ready;

    // Last word: bytes that are not part of the message are replaced
    reg [31:0] masked;
    reg [1:0]  nbytes;       // 0 also stands for 4, see "whole"
    always @* begin
        casez (in_keep)
            4'b0???: begin masked = 32'h80000000;                  nbytes = 2'd0; end
            4'b10??: begin masked = {in_data[31:24], 24'h800000};  nbytes = 2'd1; end
            4'b110?: begin masked = {in_data[31:16], 16'h8000};    nbytes = 2'd2; end
            4'b1110: begin masked = {in_data[31:8],  8'h80};       nbytes = 2'd3; end
            default: begin masked = in_data;                       nbytes = 2'd0; end
        endcase
    end
    wire whole = &in_keep;   // all four bytes used, the 1 bit needs its own word

    wire [63:0] length = {blocks, tail, 3'b000};   // in bits

    // One word enters the buffer in every clock that it is not full
    wire push = !full && (st != DATA || in_valid);
    reg [31:0] word;
    always @* begin
        case (st)
            DATA:    word = in_last ? masked : in_data;
            ONE:     word = 32'h80000000;
            ZERO:    word = 32'd0;
            default: word = cnt[0] ? length[31:0] : length[63:32];
        endcase
    end

    // After the 1 bit: zeros until word 14, in the next block if need be
    wire [3:0] pos      = cnt[3:0];
    wire [1:0] st_after = (pos == 4'd13) ? LEN : ZERO;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            st <= DATA;  cnt <= 5'd0;  buffer <= 512'd0;  blocks <= 55'd0;  tail <= 6'd0;
            start <= 1'b1;  blk_first <= 1'b0;  blk_last <= 1'b0;  blk_sha224 <= 1'b0;
        end else if (clear) begin
            st <= DATA;  cnt <= 5'd0;  buffer <= 512'd0;  blocks <= 55'd0;  tail <= 6'd0;
            start <= 1'b1;  blk_first <= 1'b0;  blk_last <= 1'b0;  blk_sha224 <= 1'b0;
        end else begin
            if (blk_valid && blk_ready) begin
                cnt       <= 5'd0;
                blk_first <= 1'b0;
                blk_last  <= 1'b0;
            end
            if (push) begin
                buffer <= {buffer[479:0], word};
                cnt    <= cnt + 5'd1;
            end
            if (take) begin
                if (start) begin
                    blk_first  <= 1'b1;
                    blk_sha224 <= in_sha224;
                    blocks     <= 55'd0;
                end
                start <= in_last;
                if (in_last) begin
                    tail <= {pos, 2'b00} + (whole ? 6'd4 : {4'd0, nbytes});
                    st   <= whole ? ONE : st_after;
                end
                // The block counter moves when a 64th message byte arrives
                if (pos == 4'd15 && (!in_last || whole)) blocks <= blocks + 55'd1;
            end
            if (push) begin
                case (st)
                    ONE, ZERO: st <= st_after;
                    LEN: if (cnt[0]) begin
                        st       <= DATA;
                        blk_last <= 1'b1;
                    end
                    default: ;
                endcase
            end
        end
    end
endmodule
