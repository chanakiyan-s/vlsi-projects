`timescale 1ns/1ps
// =============================================================================
// Reference model: what a correct cache must do for each request
// -----------------------------------------------------------------------------
// Written in a different way from the RTL on purpose:
//  * arch[]  - the memory as the program sees it. No cache at all. Every load
//              must return arch[address], whatever the cache does.
//  * lines   - a behavioural cache that predicts hit or miss, the victim and
//              the exact order of memory commands. True LRU uses time stamps
//              (the RTL uses pair bits). Pseudo-LRU remembers, for each range
//              of ways, which half was used last (the RTL uses a heap tree).
// =============================================================================
module ref_model #(
    parameter ADDR_W = 14, WAYS = 4, SETS = 16, LINE_WORDS = 4, REPL = 0
)();
    localparam WORDS = 1 << (ADDR_W-2);
    reg [31:0] arch [0:WORDS-1];
    reg        vld  [0:SETS*WAYS-1];
    reg        dty  [0:SETS*WAYS-1];
    integer    lin  [0:SETS*WAYS-1];              // line number held
    integer    last [0:SETS*WAYS-1];              // time of last use
    reg        up_used [0:SETS*(WAYS+1)*WAYS-1];  // [set][size of range][first way]
    integer    now = 0;
    integer    n_acc = 0, n_hit = 0, n_miss = 0, n_wb = 0;

    // expected responses {is_write, hit, data}, commands {we, address}, write data
    reg [33:0]     q_resp [$];
    reg [ADDR_W:0] q_cmd  [$];
    reg [31:0]     q_wdat [$];
    reg [ADDR_W:0] cmd;

    // coverage
    integer cov_hit_way [0:WAYS-1], cov_vic_way [0:WAYS-1];
    integer cov_clean_vic = 0, cov_flush_wb = 0;
    integer k;
    initial for (k = 0; k < WAYS; k = k + 1) begin cov_hit_way[k] = 0; cov_vic_way[k] = 0; end

    task clear;
        integer i;
        begin
            for (i = 0; i < SETS*WAYS; i = i + 1) begin
                vld[i] = 0; dty[i] = 0; lin[i] = 0; last[i] = -WAYS + (i % WAYS);
            end
            for (i = 0; i < SETS*(WAYS+1)*WAYS; i = i + 1) up_used[i] = 1;
            q_resp = {}; q_cmd = {}; q_wdat = {};
        end
    endtask

    function integer choose(input integer set);
        integer i, lo, size;
        reg found;
        begin
            choose = 0; found = 0;
            for (i = 0; i < WAYS; i = i + 1)
                if (!found && !vld[set*WAYS+i]) begin choose = i; found = 1; end
            if (!found && REPL == 0) begin
                for (i = 1; i < WAYS; i = i + 1)
                    if (last[set*WAYS+i] < last[set*WAYS+choose]) choose = i;
            end else if (!found) begin
                lo = 0;
                for (size = WAYS; size > 1; size = size / 2)
                    if (!up_used[(set*(WAYS+1) + size)*WAYS + lo]) lo = lo + size/2;
                choose = lo;
            end
        end
    endfunction

    task push_line(input integer line);
        integer i;
        begin
            cmd = line*LINE_WORDS*4; cmd[ADDR_W] = 1'b1;   // sized: Icarus needs an exact width
            q_cmd.push_back(cmd);
            for (i = 0; i < LINE_WORDS; i = i + 1) q_wdat.push_back(arch[line*LINE_WORDS + i]);
            n_wb = n_wb + 1;
        end
    endtask

    task access(input we, input [ADDR_W-1:0] addr, input [31:0] wdata, input [3:0] strb);
        integer word, line, set, way, i, e, lo, size;
        reg hit;
        begin
            word = addr / 4; line = word / LINE_WORDS; set = line % SETS;
            hit = 0; way = 0;
            for (i = 0; i < WAYS; i = i + 1)
                if (vld[set*WAYS+i] && lin[set*WAYS+i] == line) begin hit = 1; way = i; end
            n_acc = n_acc + 1;
            if (hit) begin n_hit = n_hit + 1; cov_hit_way[way] = cov_hit_way[way] + 1; end
            else begin
                n_miss = n_miss + 1;
                way = choose(set);
                e = set*WAYS + way;
                if (vld[e]) cov_vic_way[way] = cov_vic_way[way] + 1;
                if (vld[e] && dty[e]) push_line(lin[e]);
                else if (vld[e]) cov_clean_vic = cov_clean_vic + 1;
                cmd = line*LINE_WORDS*4;
                q_cmd.push_back(cmd);
                vld[e] = 1; dty[e] = 0; lin[e] = line;
            end
            e = set*WAYS + way;
            q_resp.push_back({we, hit, arch[word]});
            if (we) begin
                for (i = 0; i < 4; i = i + 1)
                    if (strb[i]) arch[word][8*i +: 8] = wdata[8*i +: 8];
                if (strb != 0) dty[e] = 1;
            end
            now = now + 1; last[e] = now;
            lo = 0;
            for (size = WAYS; size > 1; size = size / 2) begin
                up_used[(set*(WAYS+1) + size)*WAYS + lo] = (way >= lo + size/2);
                if (way >= lo + size/2) lo = lo + size/2;
            end
        end
    endtask

    task flush;
        integer e;
        begin
            for (e = 0; e < SETS*WAYS; e = e + 1) begin
                if (vld[e] && dty[e]) begin push_line(lin[e]); cov_flush_wb = cov_flush_wb + 1; end
                vld[e] = 0; dty[e] = 0;
            end
        end
    endtask
endmodule
