// Composite-field S-box: SubBytes (inv = 0) and InvSubBytes (inv = 1) sharing
// one GF(2^8) inverter. No table: the inverse is computed in GF((2^4)^2),
// where it needs only 4-bit arithmetic.
//
//   forward: x -> to_tower -> inverse -> from_tower -> affine      -> y
//   inverse: x -> inverse affine -> to_tower -> inverse -> from_tower -> y
//
// GF(2^4)     : modulo z^4 + z + 1
// GF((2^4)^2) : modulo w^2 + w + LAMBDA, LAMBDA = 4'hC
// The constants come from tools/gen_sbox.py --field.
module aes_sbox_cf (
    input  wire       inv,
    input  wire [7:0] x,
    output reg  [7:0] y
);
    localparam [3:0] LAMBDA = 4'hC;

    function [3:0] mul4(input [3:0] a, input [3:0] b);
        reg [6:0] p;
        begin
            p = ({3'b0, a} & {7{b[0]}}) ^ ({2'b0, a, 1'b0} & {7{b[1]}})
              ^ ({1'b0, a, 2'b0} & {7{b[2]}}) ^ ({a, 3'b0} & {7{b[3]}});
            // z^4 = z + 1,  z^5 = z^2 + z,  z^6 = z^3 + z^2
            mul4 = p[3:0] ^ {p[6], p[6] ^ p[5], p[5] ^ p[4], p[4]};
        end
    endfunction

    function [3:0] sq4(input [3:0] a);      // squaring is linear in GF(2^n)
        sq4 = {a[3], a[3] ^ a[1], a[2], a[2] ^ a[0]};
    endfunction

    function [3:0] inv4(input [3:0] a);
        case (a)
            4'h0: inv4 = 4'h0;  4'h1: inv4 = 4'h1;  4'h2: inv4 = 4'h9;  4'h3: inv4 = 4'hE;
            4'h4: inv4 = 4'hD;  4'h5: inv4 = 4'hB;  4'h6: inv4 = 4'h7;  4'h7: inv4 = 4'h6;
            4'h8: inv4 = 4'hF;  4'h9: inv4 = 4'h2;  4'hA: inv4 = 4'hC;  4'hB: inv4 = 4'h5;
            4'hC: inv4 = 4'hA;  4'hD: inv4 = 4'h4;  4'hE: inv4 = 4'h3;  default: inv4 = 4'h8;
        endcase
    endfunction

    function [7:0] to_tower(input [7:0] a);
        to_tower = ({8{a[0]}} & 8'h01) ^ ({8{a[1]}} & 8'h5A) ^ ({8{a[2]}} & 8'h23) ^ ({8{a[3]}} & 8'h2C)
                 ^ ({8{a[4]}} & 8'h40) ^ ({8{a[5]}} & 8'h92) ^ ({8{a[6]}} & 8'h4A) ^ ({8{a[7]}} & 8'hDA);
    endfunction

    function [7:0] from_tower(input [7:0] a);
        from_tower = ({8{a[0]}} & 8'h01) ^ ({8{a[1]}} & 8'hE0) ^ ({8{a[2]}} & 8'h5D) ^ ({8{a[3]}} & 8'hB0)
                   ^ ({8{a[4]}} & 8'h42) ^ ({8{a[5]}} & 8'hE5) ^ ({8{a[6]}} & 8'h10) ^ ({8{a[7]}} & 8'h82);
    endfunction

    function [7:0] affine(input [7:0] b);
        affine = b ^ {b[6:0], b[7]} ^ {b[5:0], b[7:6]} ^ {b[4:0], b[7:5]} ^ {b[3:0], b[7:4]} ^ 8'h63;
    endfunction

    function [7:0] inv_affine(input [7:0] b);
        inv_affine = {b[6:0], b[7]} ^ {b[4:0], b[7:5]} ^ {b[1:0], b[7:2]} ^ 8'h05;
    endfunction

    // Inverse of (h*w + l):  d = LAMBDA*h^2 + h*l + l^2
    //                        (h*w + l)^-1 = (h/d)*w + (h + l)/d
    reg [7:0] t, r;
    reg [3:0] h, l, d, d_inv;
    always @(*) begin
        t      = to_tower(inv ? inv_affine(x) : x);
        {h, l} = t;
        d      = mul4(sq4(h), LAMBDA) ^ mul4(h, l) ^ sq4(l);
        d_inv  = inv4(d);
        r      = from_tower({mul4(h, d_inv), mul4(h ^ l, d_inv)});
        y      = inv ? r : affine(r);
    end
endmodule
