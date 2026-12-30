// Atomic snooping bus: one transaction at a time, round-robin arbitration.
// All coherence decisions that need a view of more than one cache are here.
//   PROTO = 0: MSI     no Exclusive state
//   PROTO = 1: MESI
//   PROTO = 2: MOESI   a dirty line can be shared without writing memory
module snoop_bus #(
    parameter N     = 4,
    parameter LA    = 28,
    parameter LB    = 128,
    parameter PROTO = 1,
    parameter CW    = (N < 2) ? 1 : $clog2(N)
) (
    input  wire            clk,
    input  wire            rst_n,
    // requests of the caches
    input  wire [N-1:0]    req,
    input  wire [2*N-1:0]  req_cmd,
    input  wire [LA*N-1:0] req_addr,
    input  wire [LB*N-1:0] req_wline,
    output wire [N-1:0]    done,
    output wire [2:0]      fill_state,
    output wire [LB-1:0]   fill_line,
    // snoop
    output wire [N-1:0]    snp_valid,
    output wire            snp_inv,
    output wire            snp_keep,
    output wire [LA-1:0]   snp_addr,
    input  wire [N-1:0]    snp_hit,
    input  wire [N-1:0]    snp_dirty,
    input  wire [LB*N-1:0] snp_line,
    // main memory, one line per transfer
    output wire            mem_valid,
    input  wire            mem_ready,
    output wire            mem_we,
    output wire [LA-1:0]   mem_addr,
    output wire [LB-1:0]   mem_wline,
    input  wire            mem_rvalid,
    input  wire [LB-1:0]   mem_rline,
    // one pulse per transaction, for performance counters
    output wire            ev_valid,
    output wire [CW-1:0]   ev_core,
    output wire [1:0]      ev_cmd,
    output wire [LA-1:0]   ev_addr
`ifdef FORMAL
    , output wire [2:0]    f_bus,
    output wire [CW-1:0]   f_last,
    output wire [LB-1:0]   f_line,
    output wire            f_shared, f_dirty
`endif
);
    localparam [2:0] I = 3'd0, S = 3'd1, E = 3'd2, M = 3'd3;
    localparam [1:0] RD = 2'd0, UPGR = 2'd2, WB = 2'd3;
    localparam [2:0] IDLE = 3'd0, SNOOP = 3'd1, MEMR = 3'd2, WAIT = 3'd3, FILL = 3'd4, MEMW = 3'd5;

    reg [2:0]    bs;
    reg [CW-1:0] core, last;
    reg [1:0]    cmd;
    reg [LA-1:0] addr;
    reg [LB-1:0] line;
    reg          shared, dirty, first;

    // ---------------- round robin: start after the last winner ----------------
    reg [CW-1:0] win;
    integer k, j;
    always @* begin
        win = last;
        for (k = N; k >= 1; k = k - 1) begin          // the nearest one is written last
            j = {{(32-CW){1'b0}}, last} + k;
            if (j >= N) j = j - N;
            if (req[j[CW-1:0]]) win = j[CW-1:0];
        end
    end

    // ---------------- line of the dirty owner (AND-OR, at most one owner) ----------------
    reg [LB-1:0] owner_line;
    integer c;
    always @* begin
        owner_line = {LB{1'b0}};
        for (c = 0; c < N; c = c + 1)
            owner_line = owner_line | ({LB{snp_dirty[c]}} & snp_line[LB*c +: LB]);
    end

    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin
            bs <= IDLE; last <= {CW{1'b0}}; first <= 1'b0;
        end else begin
            first <= (bs == IDLE) && (|req);
            case (bs)
                IDLE:  if (|req) begin
                           last <= win;
                           bs   <= (req_cmd[2*win +: 2] == WB) ? MEMW : SNOOP;
                       end
                SNOOP: bs <= (cmd == UPGR) ? IDLE : (|snp_dirty) ? FILL : MEMR;
                MEMR:  if (mem_ready)  bs <= WAIT;
                WAIT:  if (mem_rvalid) bs <= FILL;
                // S must mean "memory is up to date" in MSI and MESI
                FILL:  bs <= (cmd == RD && dirty && PROTO != 2) ? MEMW : IDLE;
                MEMW:  if (mem_ready)  bs <= IDLE;
                default: bs <= IDLE;
            endcase
        end

    always @(posedge clk)
        case (bs)
            IDLE:  begin
                       core <= win;
                       cmd  <= req_cmd[2*win +: 2];
                       addr <= req_addr[LA*win +: LA];
                       line <= req_wline[LB*win +: LB];
                   end
            SNOOP: begin
                       shared <= |snp_hit;
                       dirty  <= |snp_dirty;
                       line   <= owner_line;
                   end
            WAIT:  line <= mem_rline;
            default: ;
        endcase

    wire [N-1:0] me = {{(N-1){1'b0}}, 1'b1} << core;
    assign snp_valid = (bs == SNOOP) ? ~me : {N{1'b0}};
    assign snp_inv   = (cmd != RD);
    assign snp_keep  = (PROTO == 2);
    assign snp_addr  = addr;

    wire finish = (bs == SNOOP && cmd == UPGR) || (bs == FILL) || (bs == MEMW && cmd == WB && mem_ready);
    assign done       = finish ? me : {N{1'b0}};
    assign fill_state = (cmd == WB) ? I : (cmd != RD) ? M : (shared || PROTO == 0) ? S : E;
    assign fill_line  = line;

    assign mem_valid = (bs == MEMR) || (bs == MEMW);
    assign mem_we    = (bs == MEMW);
    assign mem_addr  = addr;
    assign mem_wline = line;

    assign ev_valid = first;
    assign ev_core  = core;
    assign ev_cmd   = cmd;
    assign ev_addr  = addr;
`ifdef FORMAL
    assign f_bus = bs;
    assign f_last = last;
    assign f_line = line;
    assign f_shared = shared;
    assign f_dirty = dirty;
`endif
endmodule
