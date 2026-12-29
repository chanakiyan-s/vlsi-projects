// One question for the SAT solver: is there any data word and any pattern of up to
// two wrong bits that the decoder handles wrongly?
//   e1 / e2 enable a first / second flipped bit, at the free positions p1 / p2.
module codec_miter #(parameter K = 32, CW = 7, HSIAO = 1, BAD = 0, ZERO = 0)
                    (input [K-1:0] din, input [7:0] p1, p2, input e1, e2, output ok);
    localparam N = K + CW;
    wire [K-1:0]  d = ZERO ? {K{1'b0}} : din;              // ZERO: see tools/prove.sh
    wire [N-1:0]  a = e1 ? {{N-1{1'b0}}, 1'b1} << p1 : 0;
    wire [N-1:0]  b = e2 ? {{N-1{1'b0}}, 1'b1} << p2 : 0;
    wire [N-1:0]  e = a ^ b;
    wire [CW-1:0] c, rc; wire [K-1:0] flip; wire ce, ue;
    ecc_enc #(.K(K), .CW(CW), .HSIAO(HSIAO)) u_enc (.d(d), .c(c));
    wire [N-1:0]  r = {c, d} ^ e;
    // BAD = 1 cuts one data bit off: the proof must then fail
    ecc_enc #(.K(K), .CW(CW), .HSIAO(HSIAO)) u_chk (.d(BAD ? r[K-1:0] & ~{{K-1{1'b0}}, 1'b1} : r[K-1:0]), .c(rc));
    ecc_dec #(.K(K), .CW(CW), .HSIAO(HSIAO)) u_dec (.synd(rc ^ r[N-1:K]), .flip(flip), .ce(ce), .ue(ue));
    wire one = (a != 0) ^ (b != 0);
    wire two = a != 0 && b != 0 && a != b;
    assign ok = two ? (ue && !ce && flip == 0)
              : one ? (ce && !ue && (r[K-1:0] ^ flip) == d)
              :       (!ce && !ue && flip == 0);
endmodule
