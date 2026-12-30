// Private write-back cache of one core, with a snoop port.
// Direct mapped, one request at a time, one hit per clock.
//
// There is no state machine here. The cache looks at the waiting request on
// every clock. If the line has the permission it needs, the request finishes.
// If not, the cache asks the bus for exactly what is missing at this moment.
// This makes the protocol races harmless: when another core takes the line
// away while we wait, the command changes by itself.
module coherent_cache #(
    parameter AW         = 32,      // byte address width
    parameter DW         = 32,      // word width, a multiple of 8
    parameter SETS       = 8,       // power of 2
    parameter LINE_WORDS = 4,       // power of 2
    parameter LA         = AW - $clog2(LINE_WORDS*DW/8),   // line address width
    parameter LB         = LINE_WORDS*DW                   // line width in bits
) (
    input  wire            clk,
    input  wire            rst_n,
    // core
    input  wire            cpu_valid,
    output wire            cpu_ready,
    input  wire [1:0]      cpu_op,        // 0 load, 1 store, 2 fetch-and-add, 3 swap
    /* verilator lint_off UNUSEDSIGNAL */  // the byte offset is ignored: words only
    input  wire [AW-1:0]   cpu_addr,
    /* verilator lint_on UNUSEDSIGNAL */
    input  wire [DW-1:0]   cpu_wdata,
    input  wire [DW/8-1:0] cpu_wstrb,     // used by store only
    output wire            cpu_rvalid,    // the request is finished
    output wire [DW-1:0]   cpu_rdata,     // value before the operation
    // our own bus transactions
    output wire            bus_req,
    output wire [1:0]      bus_cmd,
    output wire [LA-1:0]   bus_addr,
    output wire [LB-1:0]   bus_wline,     // victim data for a write-back
    input  wire            bus_done,      // our transaction takes effect now
    input  wire [2:0]      fill_state,
    input  wire [LB-1:0]   fill_line,
    // transactions of the other cores
    input  wire            snp_valid,
    input  wire            snp_inv,       // 1 = the other core wants to write
    input  wire [LA-1:0]   snp_addr,
    input  wire            snp_keep,      // 1 = a dirty owner stays owner (MOESI)
    output wire            snp_hit,
    output wire            snp_dirty,
    output wire [LB-1:0]   snp_line
`ifdef FORMAL
    , input wire [LA-1:0]  f_look,        // the proof looks at this line
    output wire [3*SETS-1:0] f_state,
    output wire [2:0]      f_st, f_own,   // its state here; state at the place we use
    output wire [LB-1:0]   f_data,
    output wire            f_busy,
    output wire [1:0]      f_op,
    output wire [LA-1:0]   f_line,
    output wire [((LINE_WORDS < 2) ? 1 : $clog2(LINE_WORDS))-1:0] f_word,
    output wire [DW-1:0]   f_wdata,
    output wire [DW/8-1:0] f_wstrb
`endif
);
    localparam [2:0] I = 3'd0, S = 3'd1, E = 3'd2, M = 3'd3, O = 3'd4;
    localparam [1:0] RD = 2'd0, RDX = 2'd1, UPGR = 2'd2, WB = 2'd3;
    localparam OFF = $clog2(DW/8);
    localparam WL  = $clog2(LINE_WORDS);
    localparam WW  = (WL == 0) ? 1 : WL;
    localparam SL  = $clog2(SETS);
    localparam IW  = (SL == 0) ? 1 : SL;
    localparam TW  = LA - SL;

    reg [3*SETS-1:0] state;                    // flip-flops: must be cleared by reset
    reg [TW-1:0]     tag  [0:SETS-1];
    reg [LB-1:0]     data [0:SETS-1];

    // ---------------- the waiting request ----------------
    reg            busy;
    reg [1:0]      op;
    reg [LA-1:0]   line_a;
    reg [WW-1:0]   word;
    wire [WW-1:0]  cpu_word;
    reg [DW-1:0]   wdata;
    reg [DW/8-1:0] wstrb;

    assign cpu_ready = !busy || cpu_rvalid;
    always @(posedge clk or negedge rst_n)
        if (!rst_n)         busy <= 1'b0;
        else if (cpu_ready) busy <= cpu_valid;
    always @(posedge clk)
        if (cpu_ready && cpu_valid) begin
            op     <= cpu_op;
            line_a <= cpu_addr[AW-1 -: LA];
            word   <= cpu_word;
            wdata  <= cpu_wdata;
            wstrb  <= cpu_wstrb;
        end

    // ---------------- lookup ----------------
    // Address: | tag | set (SL bits) | word (WL bits) | byte (OFF bits) |
    // A field can be 0 bits wide, which Verilog can't select, hence the generates.
    wire [IW-1:0] idx, sidx;
    generate
        if (WL == 0) begin : g_w1 assign cpu_word = 1'b0; end
        else begin : g_w assign cpu_word = cpu_addr[OFF +: WW]; end
        if (SL == 0) begin : g_one assign idx = 1'b0; assign sidx = 1'b0; end
        else begin : g_many assign idx = line_a[IW-1:0]; assign sidx = snp_addr[IW-1:0]; end
    endgenerate

    wire [2:0]    st      = state[3*idx +: 3];
    wire [LB-1:0] line    = data[idx];
    wire          match   = (st != I) && (tag[idx] == line_a[LA-1 -: TW]);
    wire          is_wr   = (op != 2'd0);
    wire          allowed = match && (!is_wr || st == M || st == E);
    // A write must not slip in while the bus takes the same line away
    wire          clash   = is_wr && snp_valid && (snp_addr == line_a);

    assign cpu_rvalid = busy && allowed && !clash;
    assign cpu_rdata  = line[DW*word +: DW];

    // ---------------- what is missing? ----------------
    wire victim = !match && (st == M || st == O);    // dirty line in the way
    assign bus_req   = busy && !allowed;
    assign bus_cmd   = victim ? WB : match ? UPGR : is_wr ? RDX : RD;
    assign bus_addr  = victim ? victim_addr : line_a;
    assign bus_wline = line;
    wire [LA-1:0] victim_addr;
    generate
        if (SL == 0) begin : g_va1 assign victim_addr = tag[idx]; end
        else begin : g_va assign victim_addr = {tag[idx], idx}; end
    endgenerate

    // ---------------- snoop answer ----------------
    wire [2:0] sst = state[3*sidx +: 3];
    assign snp_hit   = snp_valid && (sst != I) && (tag[sidx] == snp_addr[LA-1 -: TW]);
    assign snp_dirty = snp_hit && (sst == M || sst == O);
    assign snp_line  = data[sidx];

    // ---------------- new word for a write ----------------
    reg [LB-1:0] merged;
    reg [DW-1:0] new_word;
    integer b;
    always @* begin
        new_word = (op == 2'd2) ? cpu_rdata + wdata : wdata;
        merged   = line;
        for (b = 0; b < DW/8; b = b + 1)
            if (op != 2'd1 || wstrb[b])
                merged[DW*word + 8*b +: 8] = new_word[8*b +: 8];
    end

    // ---------------- state and arrays ----------------
    wire commit_wr = cpu_rvalid && is_wr;
    always @(posedge clk or negedge rst_n)
        if (!rst_n) state <= {SETS{I}};
        else begin
            if (commit_wr) state[3*idx +: 3] <= M;            // E to M costs no bus access
            if (snp_hit)   state[3*sidx +: 3] <= snp_inv ? I : (snp_keep && snp_dirty) ? O : S;
            if (bus_done)  state[3*idx +: 3] <= fill_state;
        end

    wire fill = bus_done && (bus_cmd == RD || bus_cmd == RDX);
    always @(posedge clk)
        if (fill) begin
            tag[idx]  <= line_a[LA-1 -: TW];
            data[idx] <= fill_line;
        end else if (commit_wr)
            data[idx] <= merged;

`ifdef FORMAL
    wire [IW-1:0] fidx;
    generate if (SL == 0) begin : g_f1 assign fidx = 1'b0; end
             else begin : g_f assign fidx = f_look[IW-1:0]; end endgenerate
    assign f_st    = (tag[fidx] == f_look[LA-1 -: TW]) ? state[3*fidx +: 3] : I;
    assign f_state = state;
    assign f_own   = st;
    assign f_data  = data[fidx];
    assign f_busy  = busy;
    assign f_op    = op;
    assign f_line  = line_a;
    assign f_word  = word;
    assign f_wdata = wdata;
    assign f_wstrb = wstrb;
`endif
endmodule
