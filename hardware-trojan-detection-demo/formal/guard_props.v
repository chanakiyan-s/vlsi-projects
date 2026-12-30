    // Added to a COPY of the guard. The core is NOT there: everything it could send
    // (c_in_ready, c_out_valid, c_out_ct) is a free input, so the result holds for every
    // possible core, with any trojan.
    // Shown on every clock of the check phase, for the pair (dec, rk) of the guard:
    //   start : ct  = dec ^ rk[79:16]                       (final key addition)
    //   step  : old = round(new), old rk = keystep(new rk)  (31 times, forward specification)
    //   end   : dec = plaintext and rk = key, or nothing is released
    // Put together, a released ct is PRESENT-80(key, plaintext).
    `include "spec.vh"
    reg [63:0] f_pt = 0, f_ct = 0;  reg [79:0] f_key = 0;
    reg [6:0]  f_age = 0;                       // clock edges since the block was accepted
    reg        f_checked = 0;                   // the end condition was seen for this block
    wire take = u_in_valid && u_in_ready && !violation;
    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin f_pt <= 0; f_ct <= 0; f_key <= 0; f_age <= 0; f_checked <= 0; end
        else begin
            if (take) begin f_pt <= u_in_pt; f_key <= u_in_key; f_age <= 0; f_checked <= 0; end
            else if (f_age != 64) f_age <= f_age + 1;
            if (due) f_ct <= c_out_ct;
            if (fsm == CHECK && cnt == 0) f_checked <= (dec == f_pt) && (rk == f_key);
        end

    // forward key schedule remembered, to show that the backward one returns to the key
    wire [79:0] K [1:32];  wire [32:1] kst, hit;
    genvar r;
    generate for (r = 1; r <= 32; r = r + 1) begin : g_f
        reg [79:0] k = 0;
        assign K[r] = k;
        always @(posedge clk or negedge rst_n)
            if (!rst_n) k <= 0;
            else if (r == 1 ? take : (fsm == WAIT && cnt == (r + 31) % 32)) k <= (r == 1) ? u_in_key : rk_f;
        if (r < 32) begin : gs
            wire known = (fsm == WAIT && (cnt == 0 || r + 1 <= cnt)) || fsm == CHECK;
            assign kst[r] = !known || (K[r+1] == spec_key(K[r], r));
        end else begin : ge
            assign kst[r] = 1'b1;
        end
        assign hit[r] = (!(fsm == WAIT && cnt == r % 32) || rk == K[r])
                     && (!(fsm == CHECK && cnt == r - 1) || rk == K[r]);
    end endgenerate

    wire active = (fsm == WAIT) || (fsm == CHECK) || (fsm == SEND);
    wire f_ok = (fsm <= LOCK) && (&kst) && (&hit)
             && (!active || pt == f_pt)
             && (!(fsm == WAIT || fsm == CHECK) || K[1] == f_key)
             && (fsm != CHECK || cnt != 31 || f_ct == (dec ^ rk[79:16]))
             && (fsm != CHECK || cnt == 0  || (dec == spec_round(unsub ^ rk_b[79:16], rk_b) && rk == spec_key(rk_b, cnt)))
             && (!(fsm == CHECK || fsm == SEND) || ct == f_ct)
             && (u_out_valid == (fsm == SEND)) && (!u_out_valid || (f_checked && u_out_ct == f_ct))
             && (u_out_valid || u_out_ct == 0)
             && (!(alarm != 0) || (!u_out_valid && !u_in_ready && !c_in_valid && {pt, ct, dec, rk} == 0))
             && ((alarm != 0) == (fsm == LOCK))
             && (c_in_valid || {c_in_key, c_in_pt} == 0)
             // user-visible timing is constant: the block comes out after exactly 64 clocks
             && (fsm != WAIT  || f_age == ((cnt == 0) ? 7'd31 : cnt - 7'd1))
             && (fsm != CHECK || f_age == 7'd63 - cnt)
             && (fsm != SEND  || f_age == 7'd64);
    always @(*) assert (f_ok);
