`timescale 1ns/1ps
// =============================================================================
// Set-associative data cache: write-back, write-allocate, blocking
// -----------------------------------------------------------------------------
//  * WAYS x SETS x LINE_WORDS 32-bit words. All three are powers of two;
//    WAYS = 1 gives a direct-mapped cache.
//  * REPL = 0: true LRU,  REPL = 1: tree pseudo-LRU. Empty ways are used first.
//  * Hits: one per clock, answered in the clock after the request is accepted.
//    Responses come in order and cannot be stalled by the CPU.
//  * Miss: write the victim back if it is dirty, read the line, then look the
//    request up again. The second look-up is an ordinary hit.
//  * flush_req: write back every dirty line and empty the cache. Hold it high
//    until flush_done is seen.
// Address bits:  | tag | set index | word in line | 2 byte bits (ignored) |
// =============================================================================
module cache_controller #(
    parameter ADDR_W     = 32,
    parameter WAYS       = 4,
    parameter SETS       = 16,
    parameter LINE_WORDS = 4,
    parameter REPL       = 0
)(
    input  wire              clk,
    input  wire              rst_n,          // asynchronous, active low
    // CPU side
    input  wire              cpu_req_valid,
    output wire              cpu_req_ready,
    input  wire              cpu_req_we,
    input  wire [ADDR_W-1:0] cpu_req_addr,
    input  wire [31:0]       cpu_req_wdata,
    input  wire [3:0]        cpu_req_wstrb,
    output wire              cpu_resp_valid, // one per request, reads and writes
    output wire [31:0]       cpu_resp_rdata, // meaningful for reads only
    input  wire              flush_req,
    output wire              flush_done,
    // Memory side: a command, then LINE_WORDS data beats. In-order memory.
    output wire              mem_req_valid,
    input  wire              mem_req_ready,
    output wire              mem_req_we,     // 1 = write a line, 0 = read a line
    output wire [ADDR_W-1:0] mem_req_addr,   // line aligned
    output wire              mem_wvalid,
    input  wire              mem_wready,
    output wire [31:0]       mem_wdata,
    output wire              mem_wlast,
    input  wire              mem_rvalid,     // the cache always accepts read data
    input  wire [31:0]       mem_rdata,
    // one-clock pulses for performance counters
    output wire              evt_hit,
    output wire              evt_miss,
    output wire              evt_writeback
);
    localparam OFF_W = $clog2(LINE_WORDS);
    localparam IDX_W = $clog2(SETS);
    localparam WAY_W = (WAYS > 1) ? $clog2(WAYS) : 1;
    localparam TAG_W = ADDR_W - IDX_W - OFF_W - 2;
    localparam TAG_P = ((TAG_W + 7) / 8) * 8;       // tag RAM is whole bytes wide
    localparam LRU_W = (WAYS == 1) ? 1 :
                       (REPL == 0) ? WAYS*(WAYS-1)/2 : WAYS-1;

    localparam [3:0] RUN      = 4'd0,   // look up, one hit per clock
                     WB_CMD   = 4'd1,   // write-back command
                     WB_DATA  = 4'd2,   // write-back data
                     RF_CMD   = 4'd3,   // refill command
                     RF_DATA  = 4'd4,   // refill data
                     REPLAY   = 4'd5,   // read the RAMs again for the stalled request
                     FL_READ  = 4'd6,   // flush: read the tags of one set
                     FL_CHECK = 4'd7,   // flush: look at one way
                     FL_DONE  = 4'd8;
    reg [3:0] state;

    // ---------------------------------------------------------------- stage 1
    // The request being looked up. The RAMs were read when it was accepted, so
    // their outputs belong to it.
    reg              s1_valid, s1_we, s1_replayed;
    reg [TAG_W-1:0]  s1_tag;
    reg [IDX_W-1:0]  s1_set;
    reg [OFF_W-1:0]  s1_word;
    reg [31:0]       s1_wdata;
    reg [3:0]        s1_wstrb;

    // Kept in flip-flops because reset must clear them all at once
    reg [WAYS-1:0]   valid [0:SETS-1];
    reg [WAYS-1:0]   dirty [0:SETS-1];
    reg [LRU_W-1:0]  lru   [0:SETS-1];

    wire [TAG_P*WAYS-1:0] tag_q;
    wire [32*WAYS-1:0]    data_q;

    // ------------------------------------------------------------ hit or miss
    wire [WAYS-1:0]  s1_vld = valid[s1_set];      // state of the set being looked up
    wire [WAYS-1:0]  s1_dty = dirty[s1_set];
    wire [LRU_W-1:0] s1_lru = lru[s1_set];
    reg  [WAYS-1:0]  hit_1h;
    reg  [WAY_W-1:0] hit_way;
    integer          w;
    always @* begin
        hit_way = {WAY_W{1'b0}};
        for (w = 0; w < WAYS; w = w + 1) begin
            hit_1h[w] = s1_vld[w] && (tag_q[TAG_P*w +: TAG_W] == s1_tag);
            if (hit_1h[w]) hit_way = hit_way | w[WAY_W-1:0];
        end
    end
    wire hit      = |hit_1h;
    wire run_hit  = (state == RUN) && s1_valid && hit;
    wire run_miss = (state == RUN) && s1_valid && !hit;
    wire wr_hit   = run_hit && s1_we;

    // ------------------------------------------------------------- forwarding
    // A write hit updates the data RAM at the end of stage 1. If the next request
    // reads the same word, its RAM read happens at that same clock edge and does
    // not see the new bytes. They are kept here and merged in one clock later.
    reg [3:0]        fwd_be;
    reg [31:0]       fwd_data;
    reg [WAY_W-1:0]  fwd_way;
    reg [31:0]       rd_word;
    integer          b;
    always @* begin
        rd_word = data_q[32*hit_way +: 32];
        for (b = 0; b < 4; b = b + 1)
            if (fwd_be[b] && fwd_way == hit_way)
                rd_word[8*b +: 8] = fwd_data[8*b +: 8];
    end

    assign cpu_resp_valid = run_hit;
    assign cpu_resp_rdata = rd_word;
    assign cpu_req_ready  = (state == RUN) && (!s1_valid || hit) && !flush_req;
    wire   accept         = cpu_req_valid && cpu_req_ready;

    wire [OFF_W-1:0] req_word = cpu_req_addr[2 +: OFF_W];
    wire [IDX_W-1:0] req_set  = cpu_req_addr[2+OFF_W +: IDX_W];
    wire [TAG_W-1:0] req_tag  = cpu_req_addr[ADDR_W-1 -: TAG_W];

    wire unused = &{1'b0, cpu_req_addr[1:0]};    // accesses are word aligned

    // ------------------------------------------------------------ replacement
    wire [LRU_W-1:0] lru_next;
    wire [WAYS-1:0]  lru_victim;
    generate
        if (WAYS == 1) begin : g_direct
            assign lru_next   = 1'b0;
            assign lru_victim = 1'b1;
            wire   unused_lru = &{1'b0, s1_lru};
        end else if (REPL == 0) begin : g_lru
            repl_lru #(.WAYS(WAYS), .SW(LRU_W)) u_repl
                (.state(s1_lru), .used(hit_1h), .next(lru_next), .victim(lru_victim));
        end else begin : g_plru
            repl_plru #(.WAYS(WAYS), .SW(LRU_W)) u_repl
                (.state(s1_lru), .used(hit_1h), .next(lru_next), .victim(lru_victim));
        end
    endgenerate

    // An empty way if there is one (lowest number first), else the policy's choice
    reg [WAY_W-1:0] pick;
    integer         p;
    always @* begin
        pick = {WAY_W{1'b0}};
        for (p = 0; p < WAYS; p = p + 1)
            if (lru_victim[p]) pick = pick | p[WAY_W-1:0];
        for (p = WAYS - 1; p >= 0; p = p - 1)
            if (!s1_vld[p]) pick = p[WAY_W-1:0];
    end

    // The line being written back or refilled
    reg [WAY_W-1:0]  line_way;
    reg [IDX_W-1:0]  line_set;
    reg [TAG_W-1:0]  line_tag;       // tag of the old line, for the write-back
    reg [OFF_W-1:0]  beat;
    reg              flushing;       // the write-back belongs to a flush
    localparam [OFF_W-1:0] LAST_BEAT = {OFF_W{1'b1}};
    localparam [WAY_W-1:0] LAST_WAY  = {WAY_W{WAYS != 1}};
    localparam [IDX_W-1:0] LAST_SET  = {IDX_W{1'b1}};

    wire wb_beat = (state == WB_DATA) && mem_wready;
    wire rf_beat = (state == RF_DATA) && mem_rvalid;
    wire rf_last = rf_beat && (beat == LAST_BEAT);

    // ------------------------------------------------------------------- RAMs
    // Read ports: new request, replay, write-back data, or flush tags.
    // During a write-back the address runs one beat ahead of the data, because
    // the RAM answers one clock later. It only advances when a beat is taken.
    wire             tag_ren  = accept || (state == REPLAY) || (state == FL_READ);
    wire [IDX_W-1:0] tag_radr = (state == RUN) ? req_set :
                                (state == FL_READ) ? line_set : s1_set;
    wire             data_ren = accept || (state == REPLAY) || (state == WB_CMD) || wb_beat;
    wire [OFF_W-1:0] wb_word  = (state == WB_CMD) ? {OFF_W{1'b0}} : beat + 1'b1;
    wire [IDX_W+OFF_W-1:0] data_radr =
        (state == RUN)    ? {req_set, req_word} :
        (state == REPLAY) ? {s1_set, s1_word}   : {line_set, wb_word};

    // Write ports: write hit, or refill
    wire [IDX_W+OFF_W-1:0] data_wadr = rf_beat ? {line_set, beat} : {s1_set, s1_word};
    wire [31:0]            data_wdat = rf_beat ? mem_rdata : s1_wdata;
    wire [TAG_P-1:0]       tag_wdat  = {{(TAG_P-TAG_W){1'b0}}, s1_tag};

    genvar g;
    generate
        for (g = 0; g < WAYS; g = g + 1) begin : g_way
            wire       refill_me = (line_way == g);
            wire [3:0] be = (rf_beat && refill_me) ? 4'hF :
                            (wr_hit  && hit_1h[g]) ? s1_wstrb : 4'h0;
            cache_ram #(.DW(TAG_P), .AW(IDX_W)) u_tag (
                .clk(clk), .wbe({(TAG_P/8){rf_last && refill_me}}), .waddr(line_set),
                .wdata(tag_wdat), .ren(tag_ren), .raddr(tag_radr),
                .rdata(tag_q[TAG_P*g +: TAG_P]));
            cache_ram #(.DW(32), .AW(IDX_W+OFF_W)) u_data (
                .clk(clk), .wbe(be), .waddr(data_wadr),
                .wdata(data_wdat), .ren(data_ren), .raddr(data_radr),
                .rdata(data_q[32*g +: 32]));
        end
    endgenerate

    // ------------------------------------------------------------ memory port
    assign mem_req_valid = (state == WB_CMD) || (state == RF_CMD);
    assign mem_req_we    = (state == WB_CMD);
    assign mem_req_addr  = {(state == WB_CMD) ? line_tag : s1_tag, line_set, {(OFF_W+2){1'b0}}};
    assign mem_wvalid    = (state == WB_DATA);
    assign mem_wdata     = data_q[32*line_way +: 32];
    assign mem_wlast     = (beat == LAST_BEAT);

    assign flush_done    = (state == FL_DONE);
    assign evt_hit       = run_hit && !s1_replayed;
    assign evt_miss      = run_miss;
    assign evt_writeback = (state == WB_CMD) && mem_req_ready;

    // ---------------------------------------------------------- state machine
    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin
            state    <= RUN;
            line_way <= {WAY_W{1'b0}};
            line_set <= {IDX_W{1'b0}};
            line_tag <= {TAG_W{1'b0}};
            beat     <= {OFF_W{1'b0}};
            flushing <= 1'b0;
        end else case (state)
            RUN: begin
                beat <= {OFF_W{1'b0}};
                if (run_miss) begin
                    line_way <= pick;
                    line_set <= s1_set;
                    line_tag <= tag_q[TAG_P*pick +: TAG_W];
                    state    <= (s1_vld[pick] && s1_dty[pick]) ? WB_CMD : RF_CMD;
                end else if (flush_req) begin
                    flushing <= 1'b1;
                    line_way <= {WAY_W{1'b0}};
                    line_set <= {IDX_W{1'b0}};
                    state    <= FL_READ;
                end
            end
            WB_CMD:  if (mem_req_ready) state <= WB_DATA;
            WB_DATA: if (mem_wready) begin
                beat <= beat + 1'b1;             // wraps to 0 for the refill
                if (mem_wlast) state <= flushing ? FL_CHECK : RF_CMD;
            end
            RF_CMD:  if (mem_req_ready) state <= RF_DATA;
            RF_DATA: if (mem_rvalid) begin
                beat <= beat + 1'b1;
                if (rf_last) state <= REPLAY;
            end
            REPLAY:  state <= RUN;
            FL_READ: state <= FL_CHECK;
            FL_CHECK:
                if (valid[line_set][line_way] && dirty[line_set][line_way]) begin
                    line_tag <= tag_q[TAG_P*line_way +: TAG_W];
                    state    <= WB_CMD;          // returns here with the line clean
                end else if (line_way != LAST_WAY)
                    line_way <= line_way + 1'b1;
                else begin
                    line_way <= {WAY_W{1'b0}};
                    line_set <= line_set + 1'b1;
                    state    <= (line_set == LAST_SET) ? FL_DONE : FL_READ;
                end
            FL_DONE: begin
                flushing <= 1'b0;
                state    <= RUN;
            end
            default: state <= RUN;
        endcase

    // ------------------------------------------------ request being looked up
    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin
            s1_valid    <= 1'b0;
            s1_replayed <= 1'b0;
            s1_we       <= 1'b0;
            s1_tag      <= {TAG_W{1'b0}};
            s1_set      <= {IDX_W{1'b0}};
            s1_word     <= {OFF_W{1'b0}};
            s1_wdata    <= 32'd0;
            s1_wstrb    <= 4'd0;
        end else if (accept) begin
            s1_valid    <= 1'b1;
            s1_replayed <= 1'b0;
            s1_we       <= cpu_req_we;
            s1_tag      <= req_tag;
            s1_set      <= req_set;
            s1_word     <= req_word;
            s1_wdata    <= cpu_req_wdata;
            s1_wstrb    <= cpu_req_wstrb;
        end else if (run_hit)
            s1_valid    <= 1'b0;
        else if (run_miss)
            s1_replayed <= 1'b1;                 // stays in stage 1 until it hits

    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin
            fwd_be   <= 4'd0;
            fwd_data <= 32'd0;
            fwd_way  <= {WAY_W{1'b0}};
        end else begin
            fwd_be <= (wr_hit && accept && req_set == s1_set && req_word == s1_word)
                      ? s1_wstrb : 4'd0;
            if (wr_hit) begin
                fwd_data <= s1_wdata;
                fwd_way  <= hit_way;
            end
        end

    // --------------------------------------------- valid, dirty and LRU state
    integer s;
    always @(posedge clk or negedge rst_n)
        if (!rst_n)
            for (s = 0; s < SETS; s = s + 1) begin
                valid[s] <= {WAYS{1'b0}};
                dirty[s] <= {WAYS{1'b0}};
                lru[s]   <= {LRU_W{1'b0}};
            end
        else begin
            if (run_hit) lru[s1_set] <= lru_next;
            if (wr_hit && |s1_wstrb) dirty[s1_set][hit_way] <= 1'b1;
            if (wb_beat && mem_wlast) dirty[line_set][line_way] <= 1'b0;
            if (rf_last) valid[line_set][line_way] <= 1'b1;
            if (state == FL_DONE)
                for (s = 0; s < SETS; s = s + 1) valid[s] <= {WAYS{1'b0}};
        end
endmodule
