`timescale 1ns/1ps
// =============================================================================
// Memory protected by a SECDED code
// -----------------------------------------------------------------------------
//  * Reads and full-word writes: one per clock. Every request is answered exactly
//    3 clocks later, in order.
//  * Partial writes (some byte strobes low) become read-modify-write: 4 clocks.
//  * A single wrong bit is corrected in the answer and also repaired in the RAM.
//  * Two wrong bits are reported (rsp_ue). A partial write to such a word is
//    dropped: new check bits would turn the damaged word into a "good" one.
//  * ADDR_ECC = 1 mixes the address into the check bits, so a word that comes
//    from the wrong row is noticed. No address bits are stored.
//  * After reset the memory is filled with valid zeros. req_ready is low until then.
//
//  clock   t           t+1            t+2                  t+3
//  read    RAM read    syndrome       correct, decide      answer; repair write
//  RMW     RAM read    syndrome       correct and merge    answer; RAM write
//  write   RAM write   -              -                    answer
// =============================================================================
module ecc_mem #(
    parameter DW       = 32,           // multiple of 8
    parameter AW       = 8,
    parameter HSIAO    = 1,
    parameter ADDR_ECC = 1,
    parameter CNTW     = 16,
    parameter PATIENCE = 16,
    // derived, do not override
    parameter K  = DW + (ADDR_ECC != 0 ? AW : 0),
    parameter CW = K <= 4 ? 4 : K <= 11 ? 5 : K <= 26 ? 6 : K <= 57 ? 7 : K <= 120 ? 8 : 9
)(
    input  wire             clk,
    input  wire             rst_n,
    output wire             init_done,
    // requests
    input  wire             req_valid,
    output wire             req_ready,
    input  wire             req_we,
    input  wire [AW-1:0]    req_addr,
    input  wire [DW-1:0]    req_wdata,
    input  wire [DW/8-1:0]  req_wstrb,
    // answers, exactly 3 clocks after the request
    output reg              rsp_valid,
    output reg              rsp_we,
    output reg  [DW-1:0]    rsp_rdata,
    output reg              rsp_ce,       // an error was found and corrected
    output reg              rsp_ue,       // data is wrong, or the partial write was dropped
    // scrubber
    input  wire             scrub_en,
    input  wire [15:0]      scrub_gap,
    output wire             scrub_pass,
    // error injection for software tests: flips these bits in the next user write
    input  wire             inj_load,
    input  wire [CW+DW-1:0] inj_mask,
    // error log
    input  wire             log_clr,
    input  wire [CNTW-1:0]  ce_limit,
    output wire [CNTW-1:0]  ce_count,
    output wire [CNTW-1:0]  ue_count,
    output wire             log_valid,
    output wire             log_ue,
    output wire             log_scrub,
    output wire [AW-1:0]    log_addr,
    output wire [CW-1:0]    log_synd,
    output wire             irq_ce,
    output wire             irq_ue
);
    // ------------------------------------------------ who gets the RAM port
    reg           run;                    // memory filled, open for requests
    reg  [AW-1:0] init_addr;
    reg           rmw_busy;               // a read-modify-write is on its way
    reg           wb_valid, wb_user;      // write-back buffer
    reg  [AW-1:0] wb_addr;
    reg  [DW-1:0] wb_data;
    wire          force_slot, scrub_go;
    wire [AW-1:0] scrub_addr;

    // Only registers in here, so there is no path from the request to ready.
    assign req_ready = run && !wb_valid && !rmw_busy && !force_slot;
    assign init_done = run;

    wire acc     = req_valid && req_ready;
    wire full    = &req_wstrb;
    wire acc_wr  = acc && req_we && full;
    wire slot    = run && !wb_valid && !rmw_busy && !acc;
    wire user_wr = acc_wr || (wb_valid && wb_user);

    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin
            run <= 1'b0; init_addr <= 0;
        end else if (!run) begin
            init_addr <= init_addr + 1'b1;
            run       <= &init_addr;
        end

    wire          ram_we   = !run || wb_valid || acc_wr;
    wire          ram_en   = ram_we || acc || scrub_go;
    wire [AW-1:0] ram_addr = !run ? init_addr : wb_valid ? wb_addr :
                             acc  ? req_addr  : scrub_addr;
    wire [DW-1:0] ram_data = !run ? {DW{1'b0}} : wb_valid ? wb_data : req_wdata;

    // ------------------------------------------------ encoder and injection
    reg  [CW+DW-1:0] inj_q;
    always @(posedge clk or negedge rst_n)
        if (!rst_n)        inj_q <= 0;
        else if (inj_load) inj_q <= inj_mask;
        else if (user_wr)  inj_q <= 0;

    wire [CW-1:0]    enc_c;
    wire [CW+DW-1:0] ram_wdata = {enc_c, ram_data} ^ (user_wr ? inj_q : {CW+DW{1'b0}});
    wire [CW+DW-1:0] ram_q;

    ecc_ram #(.WIDTH(CW+DW), .AW(AW)) u_ram (.clk(clk), .en(ram_en), .we(ram_we),
        .addr(ram_addr), .wdata(ram_wdata), .rdata(ram_q));

    // ------------------------------------------------ t+1: syndrome
    reg            s1_valid, s1_we, s1_full, s1_scrub;
    reg [AW-1:0]   s1_addr;
    reg [DW-1:0]   s1_wdata;
    reg [DW/8-1:0] s1_wstrb;
    wire [CW-1:0]  chk_c;

    generate
        if (ADDR_ECC != 0) begin : g_addr
            ecc_enc #(.K(K), .CW(CW), .HSIAO(HSIAO)) u_enc (.d({ram_addr, ram_data}), .c(enc_c));
            ecc_enc #(.K(K), .CW(CW), .HSIAO(HSIAO)) u_chk (.d({s1_addr, ram_q[DW-1:0]}), .c(chk_c));
        end else begin : g_plain
            ecc_enc #(.K(K), .CW(CW), .HSIAO(HSIAO)) u_enc (.d(ram_data), .c(enc_c));
            ecc_enc #(.K(K), .CW(CW), .HSIAO(HSIAO)) u_chk (.d(ram_q[DW-1:0]), .c(chk_c));
        end
    endgenerate

    // ------------------------------------------------ t+2: correct and decide
    reg            s2_valid, s2_we, s2_full, s2_scrub;
    reg [AW-1:0]   s2_addr;
    reg [DW-1:0]   s2_wdata, s2_rdata;
    reg [DW/8-1:0] s2_wstrb;
    reg [CW-1:0]   s2_synd;
    wire [K-1:0]   flip;
    wire           dec_ce, dec_ue;

    ecc_dec #(.K(K), .CW(CW), .HSIAO(HSIAO)) u_dec (.synd(s2_synd), .flip(flip), .ce(dec_ce), .ue(dec_ue));

    // "One address bit is wrong" can't be repaired: the data belongs to another row.
    wire addr_err;
    generate
        if (ADDR_ECC != 0) begin : g_aerr
            assign addr_err = |flip[K-1:DW];
        end else begin : g_noaerr
            assign addr_err = 1'b0;
        end
    endgenerate

    wire s2_read = s2_valid && !(s2_we && s2_full);          // it did read the RAM
    wire s2_rmw  = s2_valid && s2_we && !s2_full;
    wire s2_ce   = s2_read && dec_ce && !addr_err;
    wire s2_ue   = s2_read && (dec_ue || addr_err);
    wire [DW-1:0] fixed = s2_rdata ^ flip[DW-1:0];
    reg  [DW-1:0] merged;
    integer b;
    always @* begin
        merged = fixed;
        for (b = 0; b < DW/8; b = b + 1)
            if (s2_we && s2_wstrb[b]) merged[b*8 +: 8] = s2_wdata[b*8 +: 8];
    end

    // A repair must not overwrite newer data: cancel it if a full write to the same
    // address was accepted in one of the two clocks since the read.
    wire newer = (s1_valid && s1_we && s1_full && s1_addr == s2_addr) ||
                 (acc_wr && req_addr == s2_addr);

    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin
            s1_valid <= 1'b0; s2_valid <= 1'b0; rsp_valid <= 1'b0;
            wb_valid <= 1'b0; rmw_busy <= 1'b0;
            rsp_ce <= 1'b0; rsp_ue <= 1'b0; rsp_we <= 1'b0;
        end else begin
            s1_valid  <= acc || scrub_go;
            s2_valid  <= s1_valid;
            rsp_valid <= s2_valid && !s2_scrub;
            rsp_we    <= s2_we;
            rsp_ce    <= s2_ce;
            rsp_ue    <= s2_ue;
            wb_valid  <= s2_rmw ? !s2_ue : (s2_ce && !newer);
            if (acc && req_we && !full) rmw_busy <= 1'b1;
            else if (s2_rmw)            rmw_busy <= 1'b0;
        end

    always @(posedge clk) begin                              // data path, no reset
        s1_we    <= acc && req_we;
        s1_full  <= full;
        s1_scrub <= !acc;
        s1_addr  <= ram_addr;
        s1_wdata <= req_wdata;
        s1_wstrb <= req_wstrb;
        s2_we    <= s1_we;
        s2_full  <= s1_full;
        s2_scrub <= s1_scrub;
        s2_addr  <= s1_addr;
        s2_wdata <= s1_wdata;
        s2_wstrb <= s1_wstrb;
        s2_rdata <= ram_q[DW-1:0];
        s2_synd  <= chk_c ^ ram_q[CW+DW-1:DW];
        rsp_rdata <= fixed;
        wb_user  <= s2_rmw;
        wb_addr  <= s2_addr;
        wb_data  <= merged;
    end

    // ------------------------------------------------ helpers
    ecc_scrub #(.AW(AW), .PATIENCE(PATIENCE)) u_scrub (.clk(clk), .rst_n(rst_n),
        .en(scrub_en), .gap(scrub_gap), .slot(slot), .go(scrub_go), .addr(scrub_addr),
        .force_slot(force_slot), .pass_done(scrub_pass));

    ecc_log #(.AW(AW), .CW(CW), .CNTW(CNTW)) u_log (.clk(clk), .rst_n(rst_n), .clr(log_clr),
        .ce(s2_ce), .ue(s2_ue), .scrub(s2_scrub), .addr(s2_addr), .synd(s2_synd),
        .ce_limit(ce_limit), .ce_count(ce_count), .ue_count(ue_count),
        .log_valid(log_valid), .log_ue(log_ue), .log_scrub(log_scrub),
        .log_addr(log_addr), .log_synd(log_synd), .irq_ce(irq_ce), .irq_ue(irq_ue));
endmodule
