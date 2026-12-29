`timescale 1ns/1ps
// =============================================================================
// Encoder and decoder test for one code
//   P  properties of the H matrix, which make it a SECDED code
//   E  encoder against the reference (textbook algorithm for Hamming)
//   D  decoder: no error, EVERY single error, EVERY double error,
//      and every triple error if TRIPLES = 1
// =============================================================================
module codec_env #(parameter K = 32, CW = 7, HSIAO = 1, TRIPLES = 0, SEED = 1)
                  (input wire start, output reg done);
    localparam N = K + CW;
    integer checks = 0, errors = 0;
    integer triples = 0, wrong_fix = 0;
    reg  [K-1:0]  d = 0;
    wire [CW-1:0] c;
    ecc_enc #(.K(K), .CW(CW), .HSIAO(HSIAO)) u_enc (.d(d), .c(c));

    reg  [N-1:0]  e = 0;                              // error pattern {check, data}
    wire [N-1:0]  r = {c, d} ^ e;                     // received word
    wire [CW-1:0] rc;
    wire [K-1:0]  flip;
    wire ce, ue;
    ecc_enc #(.K(K), .CW(CW), .HSIAO(HSIAO)) u_chk (.d(r[K-1:0]), .c(rc));
    ecc_dec #(.K(K), .CW(CW), .HSIAO(HSIAO)) u_dec (.synd(rc ^ r[N-1:K]), .flip(flip), .ce(ce), .ue(ue));
    wire [K-1:0] fixed = r[K-1:0] ^ flip;

    ecc_ref #(.K(K), .CW(CW), .HSIAO(HSIAO)) u_ref ();

    task chk(input ok, input [8*36-1:0] m); begin
        checks = checks + 1;
        if (ok !== 1'b1) begin
            errors = errors + 1;
            if (errors < 6) $display("  [ERR] K=%0d HSIAO=%0d %0s d=%h e=%h", K, HSIAO, m, d, e);
            if ($test$plusargs("stop")) $finish;         // used by the bug injection
        end
    end endtask

    integer seed = SEED, i, j, k, n, w, tot, lo, hi, minw;
    integer rows [0:CW-1];
    reg [(1<<CW)-1:0] used;
    reg [CW-1:0] s;
    function integer wt(input [CW-1:0] v); integer b; begin wt = 0; for (b = 0; b < CW; b = b + 1) wt = wt + v[b]; end endfunction
    function integer choose(input integer a, input integer b); integer q; begin
        choose = 1; for (q = 1; q <= b; q = q + 1) choose = choose * (a - b + q) / q; end endfunction
    task rnd; integer q; begin for (q = 0; q < K; q = q + 1) d[q] = $random(seed); end endtask
    task pick(input integer t); begin
        case (t) 0: d = 0; 1: d = {K{1'b1}}; 2: d = {(K+1)/2{2'b10}}; 3: d = {(K+1)/2{2'b01}}; default: rnd; endcase
    end endtask

    initial begin
        done = 0; wait (start && u_ref.ready); #1;
        // ---------------- P: matrix properties
        used = 0; tot = CW;
        for (j = 0; j < CW; j = j + 1) rows[j] = 1;
        for (i = 0; i < K; i = i + 1) begin
            s = u_ref.col[i];
            chk(^s === 1'b1, "column weight is not odd");
            chk(wt(s) >= 3, "data column looks like a check bit");
            chk(!used[s], "two equal columns");
            used[s] = 1'b1; tot = tot + wt(s);
            for (j = 0; j < CW; j = j + 1) rows[j] = rows[j] + s[j];
        end
        if (HSIAO) begin
            // the smallest possible number of ones: lightest columns first
            minw = CW; n = K;
            for (w = 3; w <= CW; w = w + 2) begin
                i = choose(CW, w); if (i > n) i = n;
                minw = minw + i * w; n = n - i;
            end
            chk(tot == minw, "more ones than a Hsiao code needs");
        end
        lo = rows[0]; hi = rows[0];
        for (j = 1; j < CW; j = j + 1) begin
            if (rows[j] < lo) lo = rows[j];
            if (rows[j] > hi) hi = rows[j];
        end
        if (HSIAO && (K == 8 || K == 16 || K == 32 || K == 64 || K == 128))
            chk(hi - lo <= 1, "rows are not balanced");

        // ---------------- E: encoder
        for (n = 0; n < 300; n = n + 1) begin
            pick(n); e = 0; #1;
            chk(c === (HSIAO ? u_ref.enc(d) : u_ref.textbook(d)), "wrong check bits");
            chk(!ce && !ue && flip == 0, "false alarm");
        end
        // ---------------- D: every single error
        for (n = 0; n < 8; n = n + 1) begin
            pick(n);
            for (i = 0; i < N; i = i + 1) begin
                e = 0; e[i] = 1'b1; #1;
                chk(ce && !ue && fixed === d, "single error not corrected");
            end
        end
        // ---------------- D: every double error
        for (n = 0; n < 2; n = n + 1) begin
            rnd;
            for (i = 0; i < N; i = i + 1) for (j = i + 1; j < N; j = j + 1) begin
                e = 0; e[i] = 1'b1; e[j] = 1'b1; #1;
                chk(ue && !ce && flip == 0, "double error not detected");
            end
        end
        // ---------------- D: every triple error. No SECDED code can handle all of
        // them. The decoder must do what the matrix says, and we count the damage.
        if (TRIPLES) begin
            rnd;
            for (i = 0; i < N; i = i + 1) for (j = i + 1; j < N; j = j + 1) for (k = j + 1; k < N; k = k + 1) begin
                e = 0; e[i] = 1'b1; e[j] = 1'b1; e[k] = 1'b1; #1;
                s = (i < K ? u_ref.col[i] : 1 << (i-K)) ^ (j < K ? u_ref.col[j] : 1 << (j-K)) ^ (k < K ? u_ref.col[k] : 1 << (k-K));
                chk(ce ^ ue, "triple error not noticed at all");
                chk(ce === (used[s] || wt(s) == 1), "wrong verdict on triple error");
                triples = triples + 1; if (ce) wrong_fix = wrong_fix + 1;
            end
        end
        $write("  %0s K=%3d + %0d: ones %3d, per row %2d..%2d, %6d checks, %0d errors", HSIAO ? "Hsiao  " : "Hamming", K, CW, tot, lo, hi, checks, errors);
        if (TRIPLES) $write(", triples miscorrected %0d of %0d (%0.1f%%)", wrong_fix, triples, 100.0*wrong_fix/triples);
        $write("\n");
        done = 1;
    end
endmodule
