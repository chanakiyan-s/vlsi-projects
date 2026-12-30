`timescale 1ns/1ps
// =============================================================================
// RISC-V platform-level interrupt controller (PLIC) with an APB4 slave port.
// Register map of the RISC-V PLIC specification 1.0.0 (all registers 32 bits):
//
//   0x000000 + 4*i            priority of source i (0 = never interrupts)
//   0x001000 + 4*w            pending bits of sources 32*w .. 32*w+31   (read only)
//   0x002000 + 0x80*c + 4*w   enable bits of context c
//   0x200000 + 0x1000*c       priority threshold of context c
//   0x200004 + 0x1000*c       read: claim        write: complete
//
// A context is one interrupt input of a CPU, for example "hart 0, machine mode".
// Addresses without a register read 0 and ignore writes. An address that is not word
// aligned, or a write with PSTRB other than 1111, gets PSLVERR and has no effect.
// =============================================================================
module plic #(
    parameter NSRC   = 31,            // sources 1 .. NSRC (at most 1023)
    parameter NCTX   = 2,             // contexts
    parameter PRIO_W = 3,             // priority bits: levels 0 .. 2^PRIO_W - 1
    parameter PIPE   = 1,             // registers in the priority tree: 0, 1 or 2
    parameter SYNC   = 2,             // synchroniser stages of the interrupt lines
    parameter CNT_W  = 2,             // counter bits for waiting edges
    parameter [1023:0] EDGE_SRC = 0   // bit i = 1: source i is edge triggered
) (
    input  wire            clk, rst_n,
    input  wire [NSRC:1]   irq,
    input  wire            psel, penable, pwrite,
    input  wire [25:0]     paddr,
    input  wire [31:0]     pwdata,
    input  wire [3:0]      pstrb,
    output reg  [31:0]     prdata,
    output wire            pready, pslverr,
    output reg  [NCTX-1:0] eip        // external interrupt pending, one per context
);
    localparam IDW = $clog2(NSRC + 1);

    // ---------------------------------------------------------------- decode
    wire        access = psel && penable;
    wire        bad    = (paddr[1:0] != 2'b00) || (pwrite && pstrb != 4'b1111);
    wire        in_ctx = (paddr[25:21] != 5'd0);
    wire        in_pri = (paddr[25:12] == 14'd0);
    wire        in_pnd = (paddr[25:12] == 14'd1);
    wire        in_en  = !in_ctx && (paddr[20:13] != 8'd0);
    wire [13:0] en_ctx = paddr[20:7] - 14'd64;          // context of an enable register
    wire [13:0] cc_ctx = paddr[25:12] - 14'h200;        // context of threshold and claim
    wire        at_thr = in_ctx && (paddr[11:2] == 10'd0);
    wire        at_cc  = in_ctx && (paddr[11:2] == 10'd1);

    wire commit = access && pready && !bad;             // the clock in which something happens
    wire wr     = commit &&  pwrite;
    wire rd     = commit && !pwrite;

    // ---------------------------------------------------------------- registers
    reg  [PRIO_W*(NSRC+1)-1:0] prio;                    // entry 0 stays 0
    wire [NSRC:0]              pending;
    // one entry per context, bit 0 of each enable entry is 0
    wire [NCTX*(NSRC+1)-1:0]   enable;
    wire [NCTX*PRIO_W-1:0]     thresh;
    wire [NCTX*IDW-1:0]        best_id;

    always @(posedge clk or negedge rst_n) begin : p_prio
        integer i;
        if (!rst_n) prio <= 0;
        else if (wr && in_pri)
            for (i = 1; i <= NSRC; i = i + 1)
                if (paddr[11:2] == i[9:0]) prio[PRIO_W*i +: PRIO_W] <= pwdata[PRIO_W-1:0];
    end

    // ---------------------------------------------------------------- claim and complete
    reg  [IDW-1:0] claim_id;                            // answer for the addressed context
    reg  [NSRC:0]  ctx_en;                              // enable bits of the addressed context
    wire [13:0]    ctx = in_ctx ? cc_ctx : en_ctx;
    always @* begin : p_claim
        integer c;
        claim_id = {IDW{1'b0}};
        ctx_en   = {(NSRC+1){1'b0}};
        for (c = 0; c < NCTX; c = c + 1) begin
            claim_id = claim_id | ({IDW{cc_ctx == c[13:0]}}    & best_id[IDW*c +: IDW]);
            ctx_en   = ctx_en   | ({(NSRC+1){ctx == c[13:0]}} & enable[(NSRC+1)*c +: NSRC+1]);
        end
    end
    wire do_claim    = rd && at_cc && (claim_id != 0);
    wire do_complete = wr && at_cc;

    // ---------------------------------------------------------------- gateways
    assign pending[0] = 1'b0;
    genvar g;
    generate
        for (g = 1; g <= NSRC; g = g + 1) begin : g_src
            wire line;
            irq_sync #(.STAGES(SYNC)) u_sync (.clk(clk), .rst_n(rst_n), .d(irq[g]), .q(line));
            plic_gateway #(.EDGE(EDGE_SRC[g] ? 1 : 0), .CNT_W(CNT_W)) u_gw (
                .clk(clk), .rst_n(rst_n), .line(line),
                .claim   (do_claim    && claim_id == g[IDW-1:0]),
                // a completion counts only if this context has the source enabled
                .complete(do_complete && pwdata == g[31:0] && ctx_en[g]),
                .pending (pending[g]));
        end
    // ---------------------------------------------------------------- selection per context
        for (g = 0; g < NCTX; g = g + 1) begin : g_ctx
            reg  [NSRC:0]     en;
            reg  [PRIO_W-1:0] thr;
            wire [PRIO_W-1:0] best_prio;
            assign enable[(NSRC+1)*g +: NSRC+1] = en;
            assign thresh[PRIO_W*g +: PRIO_W]   = thr;
            always @(posedge clk or negedge rst_n) begin : p_regs
                integer e;
                if (!rst_n) begin
                    en  <= {(NSRC+1){1'b0}};
                    thr <= {PRIO_W{1'b0}};
                end else begin
                    if (wr && in_en && en_ctx == g[13:0])
                        for (e = 1; e <= NSRC; e = e + 1)
                            if (paddr[6:2] == e[9:5]) en[e] <= pwdata[e[4:0]];
                    if (wr && at_thr && cc_ctx == g[13:0]) thr <= pwdata[PRIO_W-1:0];
                end
            end
            plic_select #(.NSRC(NSRC), .PW(PRIO_W), .IDW(IDW), .PIPE(PIPE)) u_sel (
                .clk(clk), .rst_n(rst_n), .active(pending & en), .prio(prio),
                .best_id(best_id[IDW*g +: IDW]), .best_prio(best_prio));
            // the threshold masks the interrupt signal only, never the claim
            always @(posedge clk or negedge rst_n)
                if (!rst_n) eip[g] <= 1'b0;
                else        eip[g] <= best_prio > thr;
        end

    // ---------------------------------------------------------------- wait states
    // After a claim or a write to a priority or enable register, the tree needs PIPE clocks
    // until its answer is right again. An APB transfer starts with a setup clock, which
    // covers PIPE = 1. For PIPE = 2, a claim that follows directly waits one more clock.
        if (PIPE < 2) begin : g_nowait
            assign pready = 1'b1;
        end else begin : g_wait
            reg [1:0] settle;
            always @(posedge clk or negedge rst_n)
                if (!rst_n)                                 settle <= 2'd0;
                else if (do_claim || (wr && (in_pri || in_en))) settle <= PIPE[1:0];
                else if (settle != 0)                       settle <= settle - 2'd1;
            assign pready = !(at_cc && !pwrite && settle != 0);
        end
    endgenerate

    // ---------------------------------------------------------------- read data
    // AND-OR multiplexers. A loop of "if (...) prdata = ..." means "the last one wins" and becomes
    // a chain as long as the number of sources. That was the longest path of the first version.
    assign pslverr = access && pready && bad;
    reg [PRIO_W-1:0] r_field;                           // priority or threshold
    reg [31:0]       r_bits;                            // pending or enable bits
    always @* begin : p_read
        integer i, c;
        r_field = {PRIO_W{1'b0}};
        r_bits  = 32'd0;
        for (i = 0; i <= NSRC; i = i + 1) begin
            r_field = r_field | ({PRIO_W{in_pri && paddr[11:2] == i[9:0]}} & prio[PRIO_W*i +: PRIO_W]);
            r_bits[i[4:0]] = r_bits[i[4:0]] | (paddr[6:2] == i[9:5] && ((in_en && ctx_en[i]) || (in_pnd && paddr[11:7] == 5'd0 && pending[i])));
        end
        for (c = 0; c < NCTX; c = c + 1)
            r_field = r_field | ({PRIO_W{at_thr && cc_ctx == c[13:0]}} & thresh[PRIO_W*c +: PRIO_W]);
        prdata = r_bits;
        prdata[PRIO_W-1:0] = prdata[PRIO_W-1:0] | r_field;
        prdata[IDW-1:0]    = prdata[IDW-1:0]    | (claim_id & {IDW{at_cc}});
        if (!rd) prdata = 32'd0;
    end
endmodule
