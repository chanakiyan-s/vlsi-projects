`timescale 1ns/1ps
// =============================================================================
// Test environment for ONE router at position (1,1) of a 4x4 address space.
//
// Source side: each of the 5*V input VCs sends its own packets; flits of the V
// VCs of a port are interleaved at random. Sink side: a model of the next
// router's buffers that returns credits at a chosen rate.
//
// Reference model: a packet-level scoreboard. When a packet is created, its
// flits and its output port (worked out from signed distances, not with the RTL
// expressions) are stored. Every flit that comes out must match the next stored
// flit of its packet. Rules checked on every clock:
//   - right output port, right data, right flit order, nothing lost or invented
//   - flits of two packets are never mixed inside one output VC
//   - packets of one input VC start to leave in the order they came
//   - the router never sends more flits than the next buffer can hold
//   - the router never returns more credits than it has buffers
//   - O1TURN: YX packets leave on the upper half of the VCs, XY on the lower
// =============================================================================
module router_env #(
    parameter V = 2, parameter D = 4, parameter DW = 32, parameter O1TURN = 0,
    parameter ID = 0, parameter DUMP = 0, parameter PK = 400
) (input wire go, output reg finished);
    localparam FW = DW + 2, VCW = (V > 1) ? $clog2(V) : 1;
    localparam MAXP = 65536, MAXL = 16;

    reg clk = 0, rst_n = 0;
    initial begin wait (go); while (finished !== 1) #5 clk = ~clk; end

    reg  [4:0] in_valid = 0; reg [5*VCW-1:0] in_vc = 0; reg [5*FW-1:0] in_flit = 0;
    wire [5*V-1:0] in_credit;
    wire [4:0] out_valid; wire [5*VCW-1:0] out_vc; wire [5*FW-1:0] out_flit;
    reg  [5*V-1:0] out_credit = 0;
    noc_router #(.V(V), .D(D), .DW(DW), .XW(2), .YW(2), .O1TURN(O1TURN)) dut (
        .clk(clk), .rst_n(rst_n), .my_x(2'd1), .my_y(2'd1),
        .in_valid(in_valid), .in_vc(in_vc), .in_flit(in_flit), .in_credit(in_credit),
        .out_valid(out_valid), .out_vc(out_vc), .out_flit(out_flit), .out_credit(out_credit));

    integer checks = 0, errors = 0;
    task chk(input ok, input [8*56-1:0] m); begin
        checks = checks + 1;
        if (ok !== 1'b1) begin errors = errors + 1;
            if (errors <= 10) $display("  [ERR] cfg %0d V=%0d D=%0d: %0s, t=%0t", ID, V, D, m, $time); end
    end endtask

    // ------------------------------- traffic knobs ------------------------------
    integer inj_pct = 0;                    // chance per clock that a port sends
    integer crd_pct [0:4];                  // chance per clock that a slot is freed
    integer len_lo = 1, len_hi = 1;
    integer mode = 0;                       // 0 any address, 1 use to_port[]
    integer to_port [0:4];
    integer quota = 0;                      // packets still to be created
    reg [4:0] port_on = 5'h1f;
    reg [V-1:0] vc_on = {V{1'b1}};

    // -------------------------------- scoreboard --------------------------------
    reg [DW-1:0] xd [0:MAXP*MAXL-1];        // expected data
    reg [2:0]    x_port [0:MAXP-1];
    reg          x_yx [0:MAXP-1];
    reg [7:0]    x_src [0:MAXP-1];          // input VC number
    integer      x_len [0:MAXP-1], x_seq [0:MAXP-1], x_nth [0:MAXP-1];
    integer made = 0, done = 0, flits_in = 0, flits_out = 0;
    integer s_id [0:5*V-1], s_pos [0:5*V-1], s_cr [0:5*V-1], s_nth [0:5*V-1];   // source VCs
    integer k_id [0:5*V-1], k_occ [0:5*V-1], k_nth [0:5*V-1];                   // sink VCs
    integer out_cnt [0:4], src_cnt [0:4];
    integer cover_ [0:24], fullhit = 0, blockcyc = 0;
    integer cyc = 0;

    function integer ref_port(input integer dx, input integer dy, input yx);
        integer hx, hy;                     // signed hops still to go
        begin
            hx = dx - 1; hy = dy - 1;
            ref_port = 0;
            if (yx) begin
                if (hx < 0) ref_port = 4; if (hx > 0) ref_port = 2;
                if (hy < 0) ref_port = 3; if (hy > 0) ref_port = 1;
            end else begin
                if (hy < 0) ref_port = 3; if (hy > 0) ref_port = 1;
                if (hx < 0) ref_port = 4; if (hx > 0) ref_port = 2;
            end
        end
    endfunction

    // Create the next packet for source VC sv.
    task make_packet(input integer sv);
        integer dx, dy, n, j; reg yx; reg [DW-1:0] w;
        begin
            yx = (O1TURN != 0) ? ((sv % V) >= V/2) : $urandom;
            dx = $urandom & 3; dy = $urandom & 3;
            if (mode == 1) case (to_port[sv / V])
                0: begin dx = 1; dy = 1; end   1: begin dx = 1; dy = 2; end
                2: begin dx = 2; dy = 1; end   3: begin dx = 1; dy = 0; end
                default: begin dx = 0; dy = 1; end
            endcase
            n = len_lo + ($urandom % (len_hi - len_lo + 1));
            for (j = 0; j < n; j = j + 1) begin
                w = {$urandom, $urandom};
                if (j == 0) begin w[1:0] = dx; w[3:2] = dy; w[4] = yx; w[5 +: 16] = made; end
                xd[made*MAXL + j] = w;
            end
            x_port[made] = ref_port(dx, dy, yx); x_yx[made] = yx; x_src[made] = sv;
            x_len[made] = n; x_seq[made] = 0; x_nth[made] = s_nth[sv]; s_nth[sv] = s_nth[sv] + 1;
            s_id[sv] = made; s_pos[sv] = 0;
            made = made + 1; quota = quota - 1;
        end
    endtask

    integer p, q, sv, pick, id, first;
    reg [FW-1:0] fl;
    initial begin for (p = 0; p < 5; p = p + 1) begin crd_pct[p] = 100; to_port[p] = 0; out_cnt[p] = 0; src_cnt[p] = 0; end
        for (p = 0; p < 25; p = p + 1) cover_[p] = 0; clear_state; end
    task clear_state; integer z; begin
        for (z = 0; z < 5*V; z = z + 1) begin
            s_id[z] = -1; s_pos[z] = 0; s_cr[z] = D; s_nth[z] = 0; k_id[z] = -1; k_occ[z] = 0; k_nth[z] = 0;
        end end endtask

    reg manual = 0;                         // directed test drives the inputs
    always @(posedge clk) if (rst_n) begin
        cyc = cyc + 1;
        // ------------------------------- check the outputs ----------------------
        checks = checks + 1;
        if (^{out_valid, in_credit} === 1'bx) chk(0, "X on a control output");
        for (p = 0; p < 5; p = p + 1) if (out_valid[p] === 1'b1) begin
            fl = out_flit[p*FW +: FW]; sv = p*V + out_vc[p*VCW +: VCW];
            flits_out = flits_out + 1; out_cnt[p] = out_cnt[p] + 1;
            chk(out_vc[p*VCW +: VCW] < V, "output VC number out of range");
            k_occ[sv] = k_occ[sv] + 1;
            chk(k_occ[sv] <= D, "sent without credit: next buffer overflows");
            if (k_occ[sv] == D) fullhit = fullhit + 1;
            if (k_id[sv] < 0) begin
                chk(fl[DW], "packet does not start with a head flit");
                id = fl[5 +: 16];
                chk(id < made && x_seq[id] == 0, "unknown or repeated packet");
                k_id[sv] = id;
                chk(x_port[id] == p, "wrong output port");
                chk(x_nth[id] == k_nth[x_src[id]], "packets of one input VC overtook each other");
                k_nth[x_src[id]] = k_nth[x_src[id]] + 1;
                if (O1TURN != 0) chk(x_yx[id] == ((sv % V) >= V/2), "packet is in the wrong half of the VCs");
                cover_[(x_src[id]/V)*5 + p] = cover_[(x_src[id]/V)*5 + p] + 1;
            end
            id = k_id[sv];
            chk(fl[DW-1:0] === xd[id*MAXL + x_seq[id]], "wrong data");
            chk(fl[DW] === (x_seq[id] == 0), "head mark wrong");
            x_seq[id] = x_seq[id] + 1; src_cnt[x_src[id]/V] = src_cnt[x_src[id]/V] + 1;
            chk(fl[DW+1] === (x_seq[id] == x_len[id]), "tail mark wrong or packet has wrong length");
            if (x_seq[id] == x_len[id]) begin k_id[sv] = -1; done = done + 1; end
        end
        // ------------------------------ credits coming back ---------------------
        for (q = 0; q < 5*V; q = q + 1) if (in_credit[q] === 1'b1) begin
            s_cr[q] = s_cr[q] + 1; chk(s_cr[q] <= D, "more credits returned than buffer slots");
        end
        // ------------------------------- free sink buffers ----------------------
        for (q = 0; q < 5*V; q = q + 1) begin
            out_credit[q] <= 1'b0;
            if (k_occ[q] > 0 && ($urandom % 100) < crd_pct[q / V]) begin
                out_credit[q] <= 1'b1; k_occ[q] = k_occ[q] - 1;
            end
        end
        // ---------------------------------- send flits --------------------------
        if (!manual) for (p = 0; p < 5; p = p + 1) begin
            in_valid[p] <= 1'b0;
            for (q = 0; q < V; q = q + 1) if (s_id[p*V+q] < 0 && quota > 0 && port_on[p] && vc_on[q]) make_packet(p*V + q);
            if (($urandom % 100) < inj_pct) begin
                pick = -1; first = $urandom % V;
                for (q = 0; q < V; q = q + 1) begin
                    sv = p*V + ((first + q) % V);
                    if (pick < 0 && s_id[sv] >= 0 && s_cr[sv] > 0) pick = sv;
                end
                if (pick < 0) blockcyc = blockcyc + 1;
                else begin
                    id = s_id[pick];
                    in_valid[p] <= 1'b1; in_vc[p*VCW +: VCW] <= pick % V;
                    in_flit[p*FW +: FW] <= {s_pos[pick] == x_len[id]-1, s_pos[pick] == 0, xd[id*MAXL + s_pos[pick]]};
                    s_cr[pick] = s_cr[pick] - 1; s_pos[pick] = s_pos[pick] + 1; flits_in = flits_in + 1;
                    if (s_pos[pick] == x_len[id]) s_id[pick] = -1;
                end
            end
        end
    end

    // --------------------------------- helpers ----------------------------------
    task do_reset; begin
        @(negedge clk) rst_n = 0; in_valid = 0; out_credit = 0; quota = 0;
        clear_state; made = 0; done = 0; flits_in = 0; flits_out = 0;
        repeat (3) @(negedge clk); chk(out_valid === 0 && in_credit === 0, "outputs not quiet in reset");
        rst_n = 1;
    end endtask
    task all_credits(input integer pct); integer z; begin for (z = 0; z < 5; z = z + 1) crd_pct[z] = pct; end endtask
    // Wait until everything was delivered, then check that nothing is left behind.
    task drain; integer w, z; begin
        w = 0;
        while ((quota > 0 || done < made) && w < 40*PK + 20000) begin @(posedge clk); #1 w = w + 1; end
        chk(done == made && quota == 0, "packets lost or stuck");
        all_credits(100); repeat (12) @(posedge clk); #1;
        chk(flits_in == flits_out, "flit count in and out differ");
        for (z = 0; z < 5*V; z = z + 1) chk(s_cr[z] == D && k_occ[z] == 0, "credits lost");
    end endtask

    integer a, b, t0, n0, k, lo, hi, m; real rate, expect_;
    integer sc [0:4];
    initial begin
        finished = 0; wait (go);
        if (DUMP) begin $dumpfile("sim/noc_router.vcd"); $dumpvars(0, dut); end
        do_reset;
        // T1: every input to every output, one flit alone: exactly 3 clocks.
        mode = 1; inj_pct = 100; len_lo = 1; len_hi = 1; t0 = checks;
        for (a = 0; a < 5; a = a + 1) for (b = 0; b < 5; b = b + 1) for (k = 0; k < V; k = k + 1) begin
            to_port[a] = b; port_on = 1 << a; vc_on = 1 << k; quota = 1;
            @(posedge clk); #1 chk(in_valid[a], "testbench did not send");
            repeat (2) @(posedge clk); #1 chk(out_valid == 0, "flit came out too early");
            @(posedge clk); #1 chk(out_valid == (1 << b), "latency is not 3 clocks");
            drain;
        end
        port_on = 5'h1f; vc_on = {V{1'b1}};

        if (DUMP) $dumpoff;

        // T2: all five ports busy, input i to output (i+k) mod 5, no conflicts.
        // One VC loses a clock per packet (the next head must wait for the tail).
        // Two or more VCs hide it. Few buffers cannot cover the credit loop.
        for (k = 0; k < 5; k = k + 1) begin
            for (a = 0; a < 5; a = a + 1) to_port[a] = (a + k) % 5;
            len_lo = 4; len_hi = 4; inj_pct = 100; all_credits(100); quota = 1000000;
            repeat (40) @(posedge clk); #1 n0 = flits_out;
            repeat (1000) @(posedge clk); #1 rate = (flits_out - n0) / 5000.0;
            quota = 0; drain;
            if (V == 1 && D >= 3)            chk(rate > 0.795 && rate < 0.805, "one VC: rate is not 4/5");
            if (V >= 2 && D * V >= 8)        chk(rate > 0.99, "output is not busy on every clock");
        end
        $display("  cfg %0d V=%0d D=%0d DW=%0d O1TURN=%0d: 25 paths in 3 clocks; 5 ports busy, 4-flit packets: %5.3f flits/clock/port", ID, V, D, DW, O1TURN, rate);
        // One long stream through one VC: shows the credit loop alone.
        port_on = 5'h02; vc_on = 1; to_port[1] = 3; len_lo = 16; len_hi = 16; quota = 1000000;
        repeat (60) @(posedge clk); #1 n0 = flits_out;
        repeat (1700) @(posedge clk); #1 rate = (flits_out - n0) / 1700.0; quota = 0; drain;
        $display("  cfg %0d one VC, 16-flit packets: %5.3f flits/clock", ID, rate);
        // The sink model frees a slot at once, so a credit is back after 3 clocks:
        // a packet needs 16*3/D + 1 clocks for D < 3, else 16 + 1. Between two real
        // routers the loop is 4 clocks; mesh_env checks that case.
        expect_ = (D < 3) ? 16.0 / (48.0/D + 1) : 16.0/17;
        chk(rate > expect_ - 0.006 && rate < expect_ + 0.006, "credit loop is not 3 clocks");
        port_on = 5'h1f; vc_on = {V{1'b1}};

        // T3: fairness. All inputs want one output all the time.
        for (b = 0; b < 5; b = b + 1) begin
            for (a = 0; a < 5; a = a + 1) to_port[a] = b;
            len_lo = 1; len_hi = 1; quota = 1000000;
            repeat (60) @(posedge clk); #1 for (a = 0; a < 5; a = a + 1) sc[a] = src_cnt[a];
            repeat (1000) @(posedge clk); #1 lo = 1 << 30; hi = 0;
            for (a = 0; a < 5; a = a + 1) begin m = src_cnt[a] - sc[a]; if (m < lo) lo = m; if (m > hi) hi = m; end
            // With 3 or 4 VCs the allocator order can favour a port a little.
            chk(lo > 0 && hi - lo <= (hi / 10) + 2, "output is not shared fairly");
            quota = 0; drain;
        end
        $display("  cfg %0d hot output: least and most served input %0d and %0d flits in 1000 clocks", ID, lo, hi);

        // T4: a blocked output. The router must take exactly 2*D flits (D sent on,
        // D waiting), and a packet on another VC must still get past.
        do_reset; mode = 1; crd_pct[2] = 0; to_port[0] = 2; port_on = 5'h01; vc_on = 1;
        len_lo = 16; len_hi = 16; quota = 1; repeat (60) @(posedge clk); #1;
        if (2*D <= 16) chk(flits_in == 2*D && flits_out == D, "blocked output: wrong number of flits taken");
        if (V > 1) begin
            n0 = done; to_port[0] = 3; vc_on = 2; len_lo = 3; len_hi = 3; quota = 1;
            repeat (30) @(posedge clk); #1 chk(done == n0 + 1, "blocked VC also blocks the other VC");
        end
        vc_on = {V{1'b1}}; port_on = 5'h1f; crd_pct[2] = 100; drain;

        // T5: flits without a head are thrown away and their credits come back.
        do_reset; manual = 1;
        for (k = 0; k < 6; k = k + 1) begin
            @(posedge clk) #1 in_valid = 5'h1f; in_vc = 0; for (p = 0; p < 5; p = p + 1) begin
                in_flit[p*FW +: FW] = {k[0], 1'b0, {DW{1'b1}}}; s_cr[p*V] = s_cr[p*V] - 1; end
            @(posedge clk) #1 in_valid = 0; repeat (3) @(posedge clk);
        end
        #1 chk(flits_out == 0, "orphan flit was forwarded"); manual = 0;
        for (a = 0; a < 5; a = a + 1) chk(s_cr[a*V] == D, "credit of an orphan flit was not returned");
        mode = 0; len_lo = 1; len_hi = 5; quota = 200; drain;

        // T6: random traffic with many different rates and packet lengths.
        for (m = 0; m < 12; m = m + 1) begin
            do_reset; mode = 0;
            inj_pct = (m % 3 == 0) ? 100 : (m % 3 == 1) ? 30 : 75;
            for (a = 0; a < 5; a = a + 1) crd_pct[a] = (m < 4) ? 100 : (m < 8) ? 25 : 15 + $urandom % 86;
            len_lo = 1; len_hi = (m % 4 == 0) ? 1 : (m % 4 == 1) ? 3 : 16;
            quota = PK; drain;
        end

        // T7: reset in the middle of heavy traffic, then normal work.
        for (m = 0; m < 5; m = m + 1) begin
            inj_pct = 100; all_credits(50); quota = 2000; repeat (100 + 7*m) @(posedge clk);
            do_reset; inj_pct = 100; quota = 100; drain;
        end
        for (a = 0; a < 25; a = a + 1) chk(cover_[a] > 0, "coverage: an input/output pair was never used");
        chk(fullhit > 0 && blockcyc > 0, "coverage: buffers never full");
        finished = 1;
    end
endmodule
