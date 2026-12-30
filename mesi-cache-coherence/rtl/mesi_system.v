// N cores' caches, the snooping bus and one port to main memory.
// Port c of a vector belongs to core c.
module mesi_system #(
    parameter N          = 4,
    parameter AW         = 32,
    parameter DW         = 32,
    parameter SETS       = 8,
    parameter LINE_WORDS = 4,
    parameter PROTO      = 1,       // 0 MSI, 1 MESI, 2 MOESI
    parameter LA         = AW - $clog2(LINE_WORDS*DW/8),
    parameter LB         = LINE_WORDS*DW,
    parameter CW         = (N < 2) ? 1 : $clog2(N)
) (
    input  wire              clk,
    input  wire              rst_n,
    input  wire [N-1:0]      cpu_valid,
    output wire [N-1:0]      cpu_ready,
    input  wire [2*N-1:0]    cpu_op,
    input  wire [AW*N-1:0]   cpu_addr,
    input  wire [DW*N-1:0]   cpu_wdata,
    input  wire [DW/8*N-1:0] cpu_wstrb,
    output wire [N-1:0]      cpu_rvalid,
    output wire [DW*N-1:0]   cpu_rdata,

    output wire              mem_valid,
    input  wire              mem_ready,
    output wire              mem_we,
    output wire [LA-1:0]     mem_addr,
    output wire [LB-1:0]     mem_wline,
    input  wire              mem_rvalid,
    input  wire [LB-1:0]     mem_rline,

    output wire              ev_valid,
    output wire [CW-1:0]     ev_core,
    output wire [1:0]        ev_cmd,
    output wire [LA-1:0]     ev_addr
`ifdef FORMAL
    , input wire [LA-1:0]    f_look,
    output wire [3*SETS*N-1:0] f_state,
    output wire [3*N-1:0]    f_st, f_own,
    output wire [LB*N-1:0]   f_data,
    output wire [N-1:0]      f_busy, f_req, f_done,
    output wire [2*N-1:0]    f_op, f_cmd,
    output wire [LA*N-1:0]   f_line, f_reqaddr,
    output wire [((LINE_WORDS < 2) ? 1 : $clog2(LINE_WORDS))*N-1:0] f_word,
    output wire [DW*N-1:0]   f_wdata,
    output wire [DW/8*N-1:0] f_wstrb,
    output wire [2:0]        f_bus,
    output wire [CW-1:0]     f_last,
    output wire [LB-1:0]     f_busline,
    output wire              f_shared, f_dirty
`endif
);
    wire [N-1:0]    req, done, snp_valid, snp_hit, snp_dirty;
    wire [2*N-1:0]  req_cmd;
    wire [LA*N-1:0] req_addr;
    wire [LB*N-1:0] req_wline, snp_line;
    wire [2:0]      fill_state;
    wire [LB-1:0]   fill_line;
    wire            snp_inv, snp_keep;
    wire [LA-1:0]   snp_addr;

`ifdef FORMAL
    localparam FW = (LINE_WORDS < 2) ? 1 : $clog2(LINE_WORDS);
`endif

    genvar c;
    generate for (c = 0; c < N; c = c + 1) begin : g_core
        coherent_cache #(.AW(AW), .DW(DW), .SETS(SETS), .LINE_WORDS(LINE_WORDS)) u_cache (
            .clk(clk), .rst_n(rst_n),
            .cpu_valid(cpu_valid[c]), .cpu_ready(cpu_ready[c]), .cpu_op(cpu_op[2*c +: 2]),
            .cpu_addr(cpu_addr[AW*c +: AW]), .cpu_wdata(cpu_wdata[DW*c +: DW]),
            .cpu_wstrb(cpu_wstrb[DW/8*c +: DW/8]),
            .cpu_rvalid(cpu_rvalid[c]), .cpu_rdata(cpu_rdata[DW*c +: DW]),
            .bus_req(req[c]), .bus_cmd(req_cmd[2*c +: 2]), .bus_addr(req_addr[LA*c +: LA]),
            .bus_wline(req_wline[LB*c +: LB]), .bus_done(done[c]),
            .fill_state(fill_state), .fill_line(fill_line),
            .snp_valid(snp_valid[c]), .snp_inv(snp_inv), .snp_keep(snp_keep), .snp_addr(snp_addr),
            .snp_hit(snp_hit[c]), .snp_dirty(snp_dirty[c]), .snp_line(snp_line[LB*c +: LB])
`ifdef FORMAL
            , .f_look(f_look), .f_state(f_state[3*SETS*c +: 3*SETS]), .f_st(f_st[3*c +: 3]), .f_own(f_own[3*c +: 3]), .f_data(f_data[LB*c +: LB]),
            .f_busy(f_busy[c]), .f_op(f_op[2*c +: 2]), .f_line(f_line[LA*c +: LA]), .f_word(f_word[FW*c +: FW]),
            .f_wdata(f_wdata[DW*c +: DW]), .f_wstrb(f_wstrb[DW/8*c +: DW/8])
`endif
        );
    end endgenerate

    snoop_bus #(.N(N), .LA(LA), .LB(LB), .PROTO(PROTO)) u_bus (
        .clk(clk), .rst_n(rst_n),
        .req(req), .req_cmd(req_cmd), .req_addr(req_addr), .req_wline(req_wline),
        .done(done), .fill_state(fill_state), .fill_line(fill_line),
        .snp_valid(snp_valid), .snp_inv(snp_inv), .snp_keep(snp_keep), .snp_addr(snp_addr),
        .snp_hit(snp_hit), .snp_dirty(snp_dirty), .snp_line(snp_line),
        .mem_valid(mem_valid), .mem_ready(mem_ready), .mem_we(mem_we), .mem_addr(mem_addr),
        .mem_wline(mem_wline), .mem_rvalid(mem_rvalid), .mem_rline(mem_rline),
        .ev_valid(ev_valid), .ev_core(ev_core), .ev_cmd(ev_cmd), .ev_addr(ev_addr)
`ifdef FORMAL
        , .f_bus(f_bus), .f_last(f_last), .f_line(f_busline), .f_shared(f_shared), .f_dirty(f_dirty)
`endif
    );
`ifdef FORMAL
    assign f_req = req;
    assign f_cmd = req_cmd;
    assign f_reqaddr = req_addr;
    assign f_done = done;
`endif
endmodule
