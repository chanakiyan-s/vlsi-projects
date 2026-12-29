`timescale 1ns/1ps
// =============================================================================
// Test environment for a whole NX x NY mesh.
//
// Reference model: every packet is stored when it is created. It must come out
// at its destination node, once, complete and unchanged. An empty network must
// deliver a packet in exactly 3 * (|dx| + |dy| + 1) clocks.
// White-box checks inside the mesh:
//   - no packet makes a turn that its routing order forbids (this is what makes
//     the network free of deadlock)
//   - when all packets are delivered, every credit counter is full again and no
//     virtual channel is reserved
// With one VC, packets of a source/destination pair must stay in order. With
// more VCs they may overtake each other: this is counted, not flagged.
// =============================================================================
module mesh_env #(
    parameter NX = 4, parameter NY = 4, parameter V = 2, parameter D = 4,
    parameter O1TURN = 0,
    parameter YX = 0,               // routing order of all packets if O1TURN = 0
    parameter ID = 0, parameter PK = 1000
) (input wire go, output reg finished);
    localparam DW = 32, FW = DW + 2, N = NX*NY;
    localparam XW = (NX > 1) ? $clog2(NX) : 1, YW = (NY > 1) ? $clog2(NY) : 1;
    localparam VCW = (V > 1) ? $clog2(V) : 1;
    localparam MAXP = 65536, MAXL = 16;

    reg clk = 0, rst_n = 0;
    initial begin wait (go); while (finished !== 1) #5 clk = ~clk; end

    reg  [N-1:0] inj_valid = 0; reg [N*VCW-1:0] inj_vc = 0; reg [N*FW-1:0] inj_flit = 0;
    wire [N*V-1:0] inj_credit;
    wire [N-1:0] ej_valid; wire [N*VCW-1:0] ej_vc; wire [N*FW-1:0] ej_flit;
    reg  [N*V-1:0] ej_credit = 0;
    noc_mesh #(.NX(NX), .NY(NY), .V(V), .D(D), .DW(DW), .O1TURN(O1TURN)) dut (
        .clk(clk), .rst_n(rst_n),
        .inj_valid(inj_valid), .inj_vc(inj_vc), .inj_flit(inj_flit), .inj_credit(inj_credit),
        .ej_valid(ej_valid), .ej_vc(ej_vc), .ej_flit(ej_flit), .ej_credit(ej_credit));

    integer checks = 0, errors = 0;
    task chk(input ok, input [8*56-1:0] m); begin
        checks = checks + 1;
        if (ok !== 1'b1) begin errors = errors + 1;
            if (errors <= 10) $display("  [ERR] mesh %0d %0dx%0d V=%0d D=%0d: %0s, t=%0t", ID, NX, NY, V, D, m, $time);
            if ($test$plusargs("stop")) $finish; end
    end endtask

    // ----------------------------- white-box monitors ---------------------------
    wire [N-1:0] quiet;             // all credits home, no VC reserved
    reg  [N-1:0] bad_turn = 0;
    genvar gx, gy, gp, gv;
    generate for (gy = 0; gy < NY; gy = gy + 1) begin : my
        for (gx = 0; gx < NX; gx = gx + 1) begin : mx
            localparam ME = gy*NX + gx;
            wire [5*V-1:0] home;
            for (gp = 0; gp < 5; gp = gp + 1) begin : mp
                for (gv = 0; gv < V; gv = gv + 1) begin : mv
                    assign home[gp*V+gv] =
                        dut.row[gy].col[gx].u_r.out[gp].u_out.st[gv].credit == D &&
                        dut.row[gy].col[gx].u_r.out[gp].u_out.busy[gv] == 1'b0;
                end
            end
            assign quiet[ME] = &home;
            // in -> out pairs of head flits that cross the switch in this clock
            integer mi, mo; reg [FW-1:0] mf; reg yxbit;
            always @(posedge clk) if (rst_n)
                for (mi = 0; mi < 5; mi = mi + 1) begin
                    mf = dut.row[gy].col[gx].u_r.cand_flit[mi*FW +: FW];
                    yxbit = mf[XW+YW];
                    for (mo = 0; mo < 5; mo = mo + 1)
                        if (dut.row[gy].col[gx].u_r.sw_gnt_o[mo*5+mi] && mf[DW]) begin
                            // N,S are ports 1,3 and E,W are ports 2,4
                            if (!yxbit && (mi == 1 || mi == 3) && (mo == 2 || mo == 4)) bad_turn[ME] = 1;
                            if ( yxbit && (mi == 2 || mi == 4) && (mo == 1 || mo == 3)) bad_turn[ME] = 1;
                            if (mi == mo && mi != 0) bad_turn[ME] = 1;      // U-turn
                        end
                end
        end
    end endgenerate

    // -------------------------------- scoreboard --------------------------------
    integer inj_pct = 0, crd_pct = 100, len_lo = 1, len_hi = 1, mode = 0, fix_dst = 0, quota = 0;
    reg [N-1:0] node_on = {N{1'b1}}; reg [V-1:0] vc_on = {V{1'b1}};
    reg [DW-1:0] xd [0:MAXP*MAXL-1];
    integer x_src [0:MAXP-1], x_dst [0:MAXP-1], x_len [0:MAXP-1], x_seq [0:MAXP-1], x_nth [0:MAXP-1], x_t [0:MAXP-1];
    integer pair_n [0:N*N-1], pair_k [0:N*N-1];
    integer s_id [0:N*V-1], s_pos [0:N*V-1], s_cr [0:N*V-1], k_id [0:N*V-1], k_occ [0:N*V-1];
    integer made = 0, done = 0, flits_in = 0, flits_out = 0, overtakes = 0, cyc = 0, total = 0;
    integer lat_last = 0; integer t_flit [0:MAXL-1];

    task clear_state; integer z; begin
        for (z = 0; z < N*V; z = z + 1) begin s_id[z] = -1; s_pos[z] = 0; s_cr[z] = D; k_id[z] = -1; k_occ[z] = 0; end
        for (z = 0; z < N*N; z = z + 1) begin pair_n[z] = 0; pair_k[z] = 0; end
        made = 0; done = 0; flits_in = 0; flits_out = 0;
    end endtask

    task make_packet(input integer sv);
        integer src, dst, len, j; reg yx; reg [DW-1:0] w; begin
            src = sv / V;
            case (mode)
                1:       dst = ($urandom % 2) ? 0 : $urandom % N;           // hot spot
                2:       dst = N - 1 - src;                                 // opposite corner
                3:       dst = fix_dst;
                default: dst = $urandom % N;
            endcase
            yx = (O1TURN != 0) ? ((sv % V) >= V/2) : (YX != 0);
            len = len_lo + $urandom % (len_hi - len_lo + 1);
            for (j = 0; j < len; j = j + 1) begin
                w = $urandom;
                if (j == 0) begin
                    w[0 +: XW] = dst % NX; w[XW +: YW] = dst / NX; w[XW+YW] = yx; w[XW+YW+1 +: 16] = made;
                end
                xd[made*MAXL + j] = w;
            end
            x_src[made] = src; x_dst[made] = dst; x_len[made] = len; x_seq[made] = 0;
            s_id[sv] = made; s_pos[sv] = 0; made = made + 1; quota = quota - 1;
        end
    endtask

    integer n, q, sv, id, first, pick, pr; reg [FW-1:0] fl;
    always @(posedge clk) if (rst_n) begin
        cyc = cyc + 1;
        checks = checks + 1;
        if (^{ej_valid, inj_credit} === 1'bx) chk(0, "X on a control output");
        for (n = 0; n < N; n = n + 1) if (ej_valid[n] === 1'b1) begin
            fl = ej_flit[n*FW +: FW]; sv = n*V + ej_vc[n*VCW +: VCW];
            flits_out = flits_out + 1; k_occ[sv] = k_occ[sv] + 1;
            chk(k_occ[sv] <= D, "ejected without credit");
            if (k_id[sv] < 0) begin
                id = fl[XW+YW+1 +: 16]; chk(fl[DW] && id < made && x_seq[id] == 0, "unknown or repeated packet");
                k_id[sv] = id; chk(x_dst[id] == n, "delivered to the wrong node");
                lat_last = cyc - x_t[id];
                pr = x_src[id]*N + n;
                if (x_nth[id] < pair_k[pr]) begin
                    overtakes = overtakes + 1;
                    if (V == 1) chk(0, "packets out of order with one VC");
                end else pair_k[pr] = x_nth[id];
            end
            id = k_id[sv];
            chk(fl[DW-1:0] === xd[id*MAXL + x_seq[id]] && fl[DW] === (x_seq[id] == 0), "wrong flit");
            t_flit[x_seq[id]] = cyc;
            x_seq[id] = x_seq[id] + 1;
            chk(fl[DW+1] === (x_seq[id] == x_len[id]), "wrong packet length");
            if (x_seq[id] == x_len[id]) begin k_id[sv] = -1; done = done + 1; total = total + 1; end
        end
        for (q = 0; q < N*V; q = q + 1) begin
            if (inj_credit[q] === 1'b1) begin s_cr[q] = s_cr[q] + 1; chk(s_cr[q] <= D, "too many credits returned"); end
            ej_credit[q] <= 1'b0;
            if (k_occ[q] > 0 && ($urandom % 100) < crd_pct) begin ej_credit[q] <= 1'b1; k_occ[q] = k_occ[q] - 1; end
        end
        for (n = 0; n < N; n = n + 1) begin
            inj_valid[n] <= 1'b0;
            for (q = 0; q < V; q = q + 1) if (s_id[n*V+q] < 0 && quota > 0 && node_on[n] && vc_on[q]) make_packet(n*V + q);
            if (($urandom % 100) < inj_pct) begin
                pick = -1; first = $urandom % V;
                for (q = 0; q < V; q = q + 1) begin
                    sv = n*V + (first + q) % V;
                    if (pick < 0 && s_id[sv] >= 0 && s_cr[sv] > 0) pick = sv;
                end
                if (pick >= 0) begin
                    id = s_id[pick];
                    if (s_pos[pick] == 0) begin
                        pr = n*N + x_dst[id]; pair_n[pr] = pair_n[pr] + 1; x_nth[id] = pair_n[pr]; x_t[id] = cyc + 1;
                    end
                    inj_valid[n] <= 1'b1; inj_vc[n*VCW +: VCW] <= pick % V;
                    inj_flit[n*FW +: FW] <= {s_pos[pick] == x_len[id]-1, s_pos[pick] == 0, xd[id*MAXL + s_pos[pick]]};
                    s_cr[pick] = s_cr[pick] - 1; s_pos[pick] = s_pos[pick] + 1; flits_in = flits_in + 1;
                    if (s_pos[pick] == x_len[id]) s_id[pick] = -1;
                end
            end
        end
    end

    task do_reset; begin
        @(negedge clk) rst_n = 0; inj_valid = 0; ej_credit = 0; quota = 0; clear_state;
        repeat (3) @(negedge clk); rst_n = 1;
    end endtask
    task drain; integer w; begin
        w = 0;
        while ((quota > 0 || done < made) && w < 250000) begin @(posedge clk); #1 w = w + 1; end
        chk(done == made && quota == 0, "packets lost or network stuck");
        crd_pct = 100; repeat (12) @(posedge clk); #1;
        chk(flits_in == flits_out, "flit count in and out differ");
        chk(&quiet, "credits or VC reservations left behind");
        chk(bad_turn == 0, "a packet made a forbidden turn");
    end endtask

    function integer iabs(input integer a); iabs = (a < 0) ? -a : a; endfunction
    integer a, b, hops, m, n0; real rate;
    initial begin
        finished = 0; clear_state; wait (go); do_reset;
        // M1: every source to every destination in an empty network.
        mode = 3; inj_pct = 100;
        for (a = 0; a < N; a = a + 1) for (b = 0; b < N; b = b + 1) begin
            node_on = 1 << a; fix_dst = b; vc_on = 1 << ((a + b) % V); quota = 1; drain;
            hops = iabs(a % NX - b % NX) + iabs(a / NX - b / NX);
            chk(lat_last == 3 * (hops + 1), "latency is not 3 clocks per router");
        end
        // M2: the credit loop between two routers, seen from the spacing of the flits
        // of one 16-flit packet. A slot is used again after 4 clocks: sent, on the
        // wire, forwarded, credit on the wire. So D < 4 slots carry D flits in 4 clocks.
        rate = 0;
        if (N > 2) begin
            node_on = 1; fix_dst = N - 1; vc_on = 1; len_lo = 16; len_hi = 16; quota = 1; drain;
            for (a = 8; a + D < 16; a = a + 1)
                chk(t_flit[a+D] - t_flit[a] == ((D < 4) ? 4 : D), "credit loop between routers is not 4 clocks");
            // Then packet after packet. A HEAD needs one clock more in each router (VC
            // allocation), so its slot is used again after 5 clocks. Full speed (16
            // flits and one gap) needs D >= 5.
            quota = 1000000;
            repeat (300) @(posedge clk); #1 n0 = flits_out;
            repeat (3400) @(posedge clk); #1 rate = (flits_out - n0) / 3400.0; quota = 0; drain;
            if (D >= 5) chk(rate > 16.0/17 - 0.005, "stream is not at full speed although D >= 5");
            if (D <  4) chk(rate < D / 4.0, "stream is faster than its credits allow");
        end
        $display("  mesh %0d %0dx%0d V=%0d D=%0d O1TURN=%0d YX=%0d: %0d paths at 3 clocks per router; one stream %5.3f flits/clock",
                 ID, NX, NY, V, D, O1TURN, YX, N*N, rate);
        node_on = {N{1'b1}}; vc_on = {V{1'b1}};
        // M3: random traffic. Patterns x load x receiver speed.
        for (m = 0; m < 9; m = m + 1) begin
            do_reset; mode = m % 3; inj_pct = (m < 3) ? 100 : (m < 6) ? 20 : 60; crd_pct = (m < 6) ? 100 : 30;
            len_lo = 1; len_hi = (m % 2) ? 5 : 16; quota = PK; drain;
        end
        // M4: reset in the middle of heavy traffic.
        for (m = 0; m < 3; m = m + 1) begin
            mode = 0; inj_pct = 100; quota = 5000; repeat (90 + 13*m) @(posedge clk);
            do_reset; inj_pct = 100; quota = 100; drain;
        end
        $display("  mesh %0d %0d packets delivered, %0d overtook an older one", ID, total, overtakes);
        finished = 1;
    end
endmodule
