// Complete combinational read path, only used to measure its size and depth.
module codec_path #(parameter K = 32, CW = 7, HSIAO = 1)
                   (input [K-1:0] d, input [CW-1:0] c, output [K-1:0] q, output ce, ue);
    wire [CW-1:0] rc; wire [K-1:0] flip;
    ecc_enc #(.K(K), .CW(CW), .HSIAO(HSIAO)) u_chk (.d(d), .c(rc));
    ecc_dec #(.K(K), .CW(CW), .HSIAO(HSIAO)) u_dec (.synd(rc ^ c), .flip(flip), .ce(ce), .ue(ue));
    assign q = d ^ flip;
endmodule

// Textbook extended Hamming encoder: the overall parity is worked out last, from the
// data AND from the finished check bits. Same result as ecc_enc, but a longer path.
module book_enc #(parameter K = 32, CW = 7, HSIAO = 0) (input [K-1:0] d, output [CW-1:0] c);
    wire [CW-1:0] x;
    ecc_enc #(.K(K), .CW(CW), .HSIAO(0)) u_enc (.d(d), .c(x));
    (* keep *) wire [CW-2:0] first = x[CW-2:0];
    assign c = {^{d, first}, first};
endmodule
