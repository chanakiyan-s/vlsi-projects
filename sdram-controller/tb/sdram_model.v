`timescale 1ns/1ps
// =============================================================================
// Behavioural SDR SDRAM chip with a rule checker
// -----------------------------------------------------------------------------
// Written from the datasheet, not from the controller: it works in nanoseconds
// and remembers *when* things happened, while the controller counts clocks.
//  - stores data, obeys DQM (writes at once, reads 2 clocks later)
//  - read data is only valid from tAC after one clock edge to tOH after the next.
//    Outside this window the pins are X, so capturing on a wrong edge is visible
//  - every broken rule raises `errors` and count[rule]
// Not modelled: burst terminate, power-down, self refresh. Using them is an error.
// =============================================================================
module sdram_model #(
    parameter DW = 16, BA_W = 2, ROW_W = 13, COL_W = 9,
    parameter GRADE = 0,                    // 0: Micron -75   1: -6A   2: -7E
    parameter REF_MAX = 4,                  // refreshes the controller may postpone
    parameter QUIET = 0                     // 1: count errors without printing
)(
    input  wire             clk, cke, cs_n, ras_n, cas_n, we_n,
    input  wire [BA_W-1:0]  ba,
    input  wire [ROW_W-1:0] a,
    input  wire [DW/8-1:0]  dqm,
    input  wire [DW-1:0]    dq_i,
    input  wire             dq_i_oe,        // the controller drives the bus
    output reg  [DW-1:0]    dq_o,
    output reg              dq_o_oe,
    input  wire             power_on,       // rising edge = power has just come up
    input  wire             restart         // rising edge = the controller was reset, the chip was not
);
    // ---------------- datasheet numbers in ns ----------------
    localparam real tRCD  = GRADE == 0 ? 20.0 : GRADE == 1 ? 18.0 : 15.0;
    localparam real tRP   = GRADE == 0 ? 20.0 : GRADE == 1 ? 18.0 : 15.0;
    localparam real tRAS  = GRADE == 0 ? 44.0 : GRADE == 1 ? 42.0 : 37.0;
    localparam real tRC   = GRADE == 0 ? 66.0 : 60.0;
    localparam real tRFC  = GRADE == 1 ? 60.0 : 66.0;
    localparam real tRRD  = GRADE == 0 ? 15.0 : GRADE == 1 ? 12.0 : 14.0;
    localparam real tWR   = GRADE == 0 ? 15.0 : GRADE == 1 ? 12.0 : 14.0;   // before PRECHARGE
    localparam real tWRA  = GRADE == 0 ?  7.5 : GRADE == 1 ?  6.0 :  7.0;   // + 1 clock, auto precharge
    localparam real tCK3  = GRADE == 0 ?  7.5 : GRADE == 1 ?  6.0 :  7.0;
    localparam real tCK2  = GRADE == 0 ? 10.0 : GRADE == 1 ? 1.0e6 : 7.5;   // -6A lists no CL2
    localparam real tAC2  = GRADE == 0 ?  6.0 : 5.4;
    localparam real tAC3  = 5.4, tOH = 3.0, tLZ = 1.0;
    localparam real tRASmax = 120000.0, tINIT = 100000.0, tREFI = 7812.5;
    localparam real NEVER = -1.0e9, EPS = 0.01;

    // ---------------- rule numbers ----------------
    localparam E_RCD = 0, E_RP = 1, E_RAS = 2, E_RC = 3, E_RFC = 4, E_RRD = 5, E_WR = 6, E_MRD = 7,
               E_INIT = 8, E_CLOSED = 9, E_OPEN = 10, E_CUT = 11, E_REFOPEN = 12, E_REFLATE = 13,
               E_RASMAX = 14, E_FIGHT = 15, E_MODE = 16, E_TCK = 17, E_UNKNOWN = 18, E_NODATA = 19, RULES = 20;
    integer count [0:RULES-1];
    integer errors = 0, n_act = 0, n_rd = 0, n_wr = 0, n_pre = 0, n_ref = 0, n_lmr = 0;
    function [8*48-1:0] text(input integer r);
        case (r)
            E_RCD:     text = "tRCD: READ or WRITE too soon after ACTIVATE";
            E_RP:      text = "tRP: bank used too soon after PRECHARGE";
            E_RAS:     text = "tRAS: row closed too early";
            E_RC:      text = "tRC: same bank activated again too soon";
            E_RFC:     text = "tRFC: command too soon after REFRESH";
            E_RRD:     text = "tRRD: two ACTIVATEs too close together";
            E_WR:      text = "tWR: PRECHARGE before the write was finished";
            E_MRD:     text = "tMRD: command too soon after LOAD MODE";
            E_INIT:    text = "power-up sequence is wrong";
            E_CLOSED:  text = "READ or WRITE to a closed bank";
            E_OPEN:    text = "ACTIVATE of a bank that is already open";
            E_CUT:     text = "a burst was cut off";
            E_REFOPEN: text = "REFRESH or LOAD MODE with a bank open";
            E_REFLATE: text = "refresh too late";
            E_RASMAX:  text = "tRAS max: row open for over 120 us";
            E_FIGHT:   text = "both sides drive the data bus";
            E_MODE:    text = "unsupported mode register value";
            E_TCK:     text = "clock too fast for this CAS latency";
            E_UNKNOWN: text = "unknown or unsupported command";
            default:   text = "no data from the controller during a write";
        endcase
    endfunction
    task err(input integer r); begin
        errors = errors + 1;  count[r] = count[r] + 1;
        if (!QUIET && errors <= 5) $display("  ERROR chip rule: %0s (t = %0.1f ns)", text(r), $realtime);
    end endtask

    // ---------------- state ----------------
    localparam NB = 1 << BA_W, NCOL = 1 << COL_W;
    reg [DW-1:0]    mem [0:(1 << (BA_W + ROW_W + COL_W)) - 1];
    reg             open [0:NB-1];
    reg [ROW_W-1:0] row  [0:NB-1];
    real            t_act [0:NB-1], t_idle [0:NB-1], t_wr [0:NB-1];   // t_idle: precharge began
    integer         busy_until [0:NB-1];    // first clock at which PRECHARGE spares the burst
    real            t_ref, t_actany, t_on, t_edge, tck, now, t_first;
    integer         cyc, c_mrd, bus_free, refs, phase;   // phase: 0 off, 1 waits for PRE, 2 for LMR, 3 ready
    integer         bl, cl, i, b;
    // write burst
    integer wleft, wbeat;  reg [BA_W-1:0] wba;  reg [ROW_W-1:0] wrow;  reg [COL_W-1:0] wcol;  reg wauto;
    // read data on its way, indexed by clock number modulo 32
    reg          rv [0:31];  reg [DW-1:0] rd [0:31];  reg [DW/8-1:0] rm [0:31];

    initial begin
        for (i = 0; i < RULES; i = i + 1) count[i] = 0;
        cyc = 0;  phase = 0;  dq_o = {DW{1'bz}};  dq_o_oe = 0;  t_edge = 0;  tck = 0;  bl = 1;  cl = 3;
    end
    always @(posedge power_on) begin
        for (b = 0; b < NB; b = b + 1) begin
            open[b] = 0;  t_act[b] = NEVER;  t_idle[b] = NEVER;  t_wr[b] = NEVER;  busy_until[b] = 0;
        end
        for (i = 0; i < 32; i = i + 1) begin rv[i] = 0;  rm[i] = 0; end
        t_ref = NEVER;  t_actany = NEVER;  t_on = $realtime;  c_mrd = -10;  bus_free = 0;  refs = 0;
        wleft = 0;  phase = 1;  n_ref = 0;
    end

    // After a controller reset the chip keeps its rows and data, but the whole
    // power-up sequence must run again. Refresh and tRAS max are not judged meanwhile.
    always @(posedge restart) if (phase != 0) begin phase = 1;  t_on = $realtime;  refs = 0; end

    // sequential burst: the low column bits wrap inside the block
    function [COL_W-1:0] beat_col(input [COL_W-1:0] c, input integer n);
        beat_col = (c & ~(bl - 1)) | ((c + n) & (bl - 1));
    endfunction
    task store(input [BA_W-1:0] sb, input [ROW_W-1:0] sr, input [COL_W-1:0] sc); begin
        if (!dq_i_oe && dqm !== {(DW/8){1'b1}}) err(E_NODATA);
        for (i = 0; i < DW/8; i = i + 1)
            if (dqm[i] !== 1'b1) mem[{sb, sr, sc}][i*8 +: 8] = (dqm[i] === 1'b0) ? dq_i[i*8 +: 8] : 8'hxx;
        t_wr[sb] = now;
    end endtask
    // The row of bank n starts to close at time t
    task close(input integer n, input real t); begin
        if (t - t_act[n] < tRAS - EPS) err(E_RAS);
        if (phase == 3 && t - t_act[n] > tRASmax) err(E_RASMAX);
        open[n] = 0;  t_idle[n] = t;
    end endtask
    task all_idle; begin
        for (b = 0; b < NB; b = b + 1) begin
            if (open[b]) err(E_REFOPEN);
            if (now - t_idle[b] < tRP - EPS) err(E_RP);
            if (now - t_act[b] < tRC - EPS)  err(E_RC);
        end
    end endtask

    wire [2:0] cmd = {ras_n, cas_n, we_n};
    always @(posedge clk) if (phase != 0) begin
        now = $realtime;  tck = now - t_edge;  t_edge = now;  cyc = cyc + 1;
        rv[(cyc + 31) % 32] = 0;  rm[(cyc + 31) % 32] = 0;      // forget the previous clock
        rm[(cyc + 2) % 32] = dqm;                               // DQM acts on reads 2 clocks later
        if (cke !== 1'b1 || cs_n === 1'bx) err(E_UNKNOWN);

        if (wleft > 0) begin                                    // rest of a write burst
            wbeat = wbeat + 1;  wleft = wleft - 1;
            store(wba, wrow, beat_col(wcol, wbeat));
        end

        if (cs_n === 1'b0 && cmd !== 3'b111) begin
            if (now - t_ref < tRFC - EPS) err(E_RFC);
            if (cyc - c_mrd < 2)          err(E_MRD);
            if (phase == 1 && (cmd !== 3'b010 || now - t_on < tINIT - EPS)) err(E_INIT);
            if (phase == 2 && cmd !== 3'b010 && cmd !== 3'b001 && cmd !== 3'b000) err(E_INIT);
            casez (cmd)
                3'b011: begin                                   // ACTIVATE
                    n_act = n_act + 1;
                    if (^{ba, a} === 1'bx) err(E_UNKNOWN);
                    if (open[ba]) err(E_OPEN);
                    if (now - t_idle[ba] < tRP - EPS)  err(E_RP);
                    if (now - t_act[ba]  < tRC - EPS)  err(E_RC);
                    if (now - t_actany   < tRRD - EPS) err(E_RRD);
                    open[ba] = 1;  row[ba] = a;  t_act[ba] = now;  t_actany = now;
                    t_wr[ba] = NEVER;  busy_until[ba] = 0;
                end
                3'b101, 3'b100: begin                           // READ, WRITE
                    if (^{ba, a} === 1'bx) err(E_UNKNOWN);
                    if (!open[ba]) err(E_CLOSED);
                    if (now - t_act[ba] < tRCD - EPS) err(E_RCD);
                    if (cyc < bus_free) err(E_CUT);
                    if (tck < (cl == 2 ? tCK2 : tCK3) - EPS) err(E_TCK);
                    bus_free = cyc + bl;  busy_until[ba] = cyc + bl;
                    if (cmd[0]) begin
                        n_rd = n_rd + 1;
                        for (i = 0; i < bl; i = i + 1) begin
                            rv[(cyc + cl + i) % 32] = 1;
                            rd[(cyc + cl + i) % 32] = mem[{ba, row[ba], beat_col(a[COL_W-1:0], i)}];
                        end
                        if (a[10]) close(ba, now + bl * tck);
                    end else begin
                        n_wr = n_wr + 1;
                        for (i = 0; i < 32; i = i + 1)          // reads still on the bus are lost
                            if (rv[i] && i != cyc % 32) err(E_CUT);
                        wba = ba;  wrow = row[ba];  wcol = a[COL_W-1:0];  wbeat = 0;  wleft = bl - 1;
                        store(ba, row[ba], beat_col(wcol, 0));
                        if (a[10]) close(ba, now + bl * tck + tWRA);  // last word + 1 clock + tWRA
                    end
                end
                3'b010: begin                                   // PRECHARGE
                    n_pre = n_pre + 1;
                    if (a[10] === 1'bx || (!a[10] && ^ba === 1'bx)) err(E_UNKNOWN);
                    for (b = 0; b < NB; b = b + 1) if (a[10] || b == ba) begin
                        if (open[b]) begin
                            if (cyc < busy_until[b])      err(E_CUT);
                            if (now - t_wr[b] < tWR - EPS) err(E_WR);
                            close(b, now);
                        end else if (now < t_idle[b]) err(E_CUT);
                    end
                    if (phase == 1 && a[10]) phase = 2;
                end
                3'b001: begin                                   // AUTO REFRESH
                    n_ref = n_ref + 1;  refs = refs + 1;
                    all_idle;
                    t_ref = now;
                end
                3'b000: begin                                   // LOAD MODE REGISTER
                    n_lmr = n_lmr + 1;
                    all_idle;
                    if (refs < 2) err(E_INIT);
                    if (a[2:0] > 3 || a[3] || (a[6:4] != 2 && a[6:4] != 3) || (a >> 7) != 0 || ba != 0) err(E_MODE);
                    bl = 1 << a[1:0];  cl = a[6:4];
                    phase = 3;  c_mrd = cyc;  n_ref = 0;  t_first = now;
                end
                default: err(E_UNKNOWN);                        // burst terminate or X
            endcase
        end

        // Refresh debt: how many should have been done since start-up?
        if (phase == 3 && n_ref + REF_MAX + 1 < (now - t_first) / tREFI) begin
            err(E_REFLATE);  t_first = t_first + tREFI;         // report each miss once
        end

        // Data pins until the next edge
        out(rv[cyc % 32], rv[(cyc + 1) % 32], rd[(cyc + 1) % 32], rm[(cyc + 1) % 32], cl == 2 ? tAC2 : tAC3);
    end

    // old/nxt: was the bus used at this edge, is it used at the next one?
    reg p_old, p_nxt;  reg [DW-1:0] p_d;  reg [DW/8-1:0] p_m;  real p_ac;  event go;
    task out(input o, input n, input [DW-1:0] d, input [DW/8-1:0] m, input real ac); begin
        p_old = o;  p_nxt = n;  p_d = d;  p_m = m;  p_ac = ac;  -> go;
    end endtask
    integer m;
    always @(go) begin
        #(tLZ)        if (p_nxt) dq_o_oe = 1;
        #(tOH - tLZ)  dq_o = {DW{1'bx}};
        #(p_ac - tOH) if (p_nxt) begin
                          dq_o = p_d;                           // a masked byte is not driven
                          for (m = 0; m < DW/8; m = m + 1) if (p_m[m] !== 1'b0) dq_o[m*8 +: 8] = 8'hzz;
                      end else begin dq_o = {DW{1'bz}};  dq_o_oe = 0; end
    end

    wire fight = dq_i_oe && dq_o_oe;
    always @(posedge fight) if (phase != 0) err(E_FIGHT);
endmodule
