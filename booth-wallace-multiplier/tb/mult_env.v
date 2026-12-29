// Tests one configuration of the multiplier. The expected value comes from the
// simulator's own wide multiplication, which knows nothing about Booth digits or
// trees. A small model of the valid bits predicts the exact clock of every result.
`timescale 1ns/1ps
module mult_env #(
    parameter W = 16, BOOTH = 1, TREE = 1, MAC = 0, PIPE = 3,
    parameter ALL  = 0,          // 1: every a, b and sign mode
    parameter RAND = 20000,      // random operations
    parameter SEED = 1
) (
    input  wire start,
    output reg  done
);
    localparam PW = 2*W;
    localparam ND = W/2 + 1;

    reg           clk, rst_n, en, in_valid, as, bs;
    reg  [W-1:0]  a, b;
    reg  [PW-1:0] c;
    wire          out_valid;
    wire [PW-1:0] p;
    integer       seed, errors, checks, i, j, n, rsts;

    booth_wallace_mult #(.W(W), .BOOTH(BOOTH), .TREE(TREE), .MAC(MAC), .PIPE(PIPE)) dut (
        .clk(clk), .rst_n(rst_n), .en(en), .in_valid(in_valid), .a(a), .b(b),
        .a_signed(as), .b_signed(bs), .c(c), .out_valid(out_valid), .p(p));

    // ---------------- reference model ----------------
    wire signed [PW+1:0] ra  = {{(W+2){as & a[W-1]}}, a};
    wire signed [PW+1:0] rb  = {{(W+2){bs & b[W-1]}}, b};
    wire signed [PW+1:0] rp  = ra * rb;
    wire        [PW-1:0] exp_now = rp[PW-1:0] + ((MAC != 0) ? c : {PW{1'b0}});

    reg [PW-1:0] ref_p [0:3];
    reg [3:0]    ref_v;
    always @(posedge clk or negedge rst_n)
        if (!rst_n) ref_v <= 4'd0;
        else if (en) begin
            ref_v    <= {ref_v[2:0], in_valid};
            ref_p[0] <= exp_now;
            ref_p[1] <= ref_p[0];
            ref_p[2] <= ref_p[1];
        end
    wire          want_v = (PIPE == 0) ? in_valid : ref_v[(PIPE == 0) ? 0 : PIPE-1];
    wire [PW-1:0] want_p = (PIPE == 0) ? exp_now  : ref_p[(PIPE == 0) ? 0 : PIPE-1];

    // ---------------- checks, once per clock, just before the rising edge ----------------
    reg  [ND*8-1:0] seen;                       // Booth coverage: 8 bit patterns per digit
    wire [W+2:0]    bx = {{2{bs & b[W-1]}}, b, 1'b0};
    integer         d;

    task fail(input [255:0] what);
        begin
            errors = errors + 1;
            if (errors <= 3)
                $display("  ERROR %0s: W=%0d BOOTH=%0d TREE=%0d MAC=%0d PIPE=%0d a=%h b=%h signs=%b%b got %b %h, want %b %h",
                         what, W, BOOTH, TREE, MAC, PIPE, a, b, as, bs, out_valid, p, want_v, want_p);
        end
    endtask

    task tick;                                  // inputs were set after the falling edge
        begin
            #4;
            if (out_valid !== want_v) fail("valid");
            else if (want_v && p !== want_p) fail("result");
            if (want_v) checks = checks + 1;
            if (in_valid) begin
                if ((dut.rows & ~dut.MASK) !== 0) fail("row bit outside the mask");
                for (d = 0; d < ND; d = d + 1) seen[d*8 + bx[2*d +: 3]] = 1'b1;
            end
            #1 clk = 1;
            #5 clk = 0;
        end
    endtask

    // ---------------- stimulus ----------------
    function [W-1:0] corner(input integer k);
        case (k)
            0:       corner = 0;
            1:       corner = 1;
            2:       corner = {W{1'b1}};                    // -1 or the largest unsigned
            3:       corner = {1'b1, {(W-1){1'b0}}};        // most negative
            4:       corner = {1'b0, {(W-1){1'b1}}};        // most positive
            5:       corner = {((W+1)/2){2'b01}};             // Booth digits all +1
            6:       corner = {((W+1)/2){2'b10}};
            default: corner = {{(W-2){1'b1}}, 2'b10};       // -2
        endcase
    endfunction

    function [127:0] wide(input integer unused);
        wide = {$random(seed), $random(seed), $random(seed), $random(seed)};
    endfunction

    function [W-1:0] operand(input integer unused);
        reg [127:0] x;
        begin
            x = wide(0);
            case ($unsigned($random(seed)) % 8)
                0:       operand = corner($unsigned($random(seed)) % 8);
                1:       operand = {W{1'b1}} << (x[15:0] % W);
                2:       operand = {W{1'b1}} >> (x[15:0] % W);
                3:       operand = x[W-1:0] & wide(0) & wide(0);    // few ones
                4:       operand = x[W-1:0] | wide(0) | wide(0);    // few zeros
                default: operand = x[W-1:0];
            endcase
        end
    endfunction

    task op(input [W-1:0] ta, input [W-1:0] tb, input [1:0] signs);
        begin
            a = ta; b = tb; {as, bs} = signs; c = wide(0); in_valid = 1; en = 1;
            tick;
        end
    endtask

    integer nbins;
    initial begin
        done = 0; errors = 0; checks = 0; seen = 0; seed = SEED; rsts = 0;
        clk = 0; rst_n = 0; en = 1; in_valid = 0; a = 0; b = 0; as = 0; bs = 0; c = 0;
        wait (start);
        tick; tick; rst_n = 1; tick;

        // 1. All pairs of corner values, then pairs of single bits
        // (all of them, or every third one if W > 32, to save time)
        for (i = 0; i < 8; i = i + 1) for (j = 0; j < 8; j = j + 1)
            for (n = 0; n < 4; n = n + 1) op(corner(i), corner(j), n[1:0]);
        for (i = 0; i < W; i = i + 1) for (j = (W > 32) ? i % 3 : 0; j < W; j = j + ((W > 32) ? 3 : 1))
            op({{(W-1){1'b0}}, 1'b1} << i, {{(W-1){1'b0}}, 1'b1} << j, $random(seed));

        // 2. Every input, if the operands are small
        if (ALL != 0)
            for (n = 0; n < 4; n = n + 1)
                for (i = 0; i < (1 << W); i = i + 1) for (j = 0; j < (1 << W); j = j + 1)
                    op(i[W-1:0], j[W-1:0], n[1:0]);

        // 3. Random operands with gaps, stalls and short resets at random moments
        for (i = 0; i < RAND; i = i + 1) begin
            a = operand(0); b = operand(0); {as, bs} = $random(seed); c = wide(0);
            in_valid = $unsigned($random(seed)) % 4 != 0;
            en       = $unsigned($random(seed)) % 4 != 0;
            if ($unsigned($random(seed)) % 500 == 0) begin
                #1 rst_n = 0; #1 rst_n = 1; rsts = rsts + 1;     // shorter than a clock
            end
            tick;
        end
        in_valid = 0; en = 1;
        repeat (5) tick;

        // Coverage: every Booth digit must have seen every pattern that can occur.
        // Digit 0 always ends in 0. The top digit contains copies of the sign bit.
        nbins = 0;
        for (i = 0; i < ND*8; i = i + 1) nbins = nbins + seen[i];
        if (nbins != 4 + 8*(ND-2) + ((W % 2 != 0) ? 6 : 3)) begin
            errors = errors + 1;
            $display("  ERROR coverage: W=%0d, %0d Booth patterns seen", W, nbins);
        end
        $display("  W=%-2d %-5s %-7s MAC=%0d PIPE=%0d %-10s %7d checks, %0d errors", W, BOOTH ? "Booth" : "AND  ",
                 TREE == 0 ? "linear " : TREE == 1 ? "Wallace" : "Dadda  ", MAC, PIPE,
                 ALL ? "all inputs" : "random    ", checks, errors);
        done = 1;
    end
endmodule
