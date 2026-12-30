// Load/store queue: all memory instructions in program order.
//  - Stores write memory only at commit, so a squashed store leaves no trace.
//  - A load may pass older stores once all their addresses are known and none overlaps it.
//  - If the youngest overlapping store holds all its bytes, the load takes them from there.
//  - If that store holds only some of the bytes, the load waits until it has left the queue.
module load_store_queue #(
    parameter AW = 3,              // 2^AW entries
    parameter TW = 4,
    parameter LBUF = 4             // loads that can be on their way to memory
) (
    input  wire          clk,
    input  wire          rst,
    // dispatch
    input  wire          al_valid,
    output wire          full,
    input  wire          al_store,
    input  wire [2:0]    al_f3,
    input  wire [31:0]   al_imm,
    input  wire [TW-1:0] al_tag,
    input  wire          al_rdy1,
    input  wire [TW-1:0] al_src1,
    input  wire [31:0]   al_val1,
    input  wire          al_rdy2,
    input  wire [TW-1:0] al_src2,
    input  wire [31:0]   al_val2,
    // common data bus, watched
    input  wire          cdb_valid,
    input  wire [TW-1:0] cdb_tag,
    input  wire [31:0]   cdb_data,
    // load result, wants the bus
    output reg           ld_valid,
    output reg  [TW-1:0] ld_tag,
    output reg  [31:0]   ld_data,
    output reg           ld_exc,
    input  wire          ld_take,
    // store is ready for commit
    output reg           st_valid,
    output reg  [TW-1:0] st_tag,
    output reg           st_exc,
    output reg  [31:0]   st_addr,
    // commit
    input  wire          store_req,
    output wire          store_ack,
    input  wire          pop,        // the oldest memory instruction commits
    // squash
    input  wire          flush,
    input  wire          kill,
    input  wire [TW-1:0] kill_tag,
    input  wire [TW-1:0] head_tag,
    // data memory
    output wire          dmem_valid,
    input  wire          dmem_ready,
    output wire          dmem_we,
    output wire [31:0]   dmem_addr,
    output wire [31:0]   dmem_wdata,
    output wire [3:0]    dmem_wstrb,
    output wire [2:0]    dmem_id,
    input  wire          dmem_rvalid,
    input  wire [2:0]    dmem_rid,
    input  wire [31:0]   dmem_rdata
);
    localparam N = 1 << AW;
    reg [AW-1:0] hd;
    reg [AW:0]   cnt;
    reg [N-1:0]  is_st, rdy1, rdy2, aok, bad, sent, got, fin;
    reg [2:0]    f3   [0:N-1];
    reg [TW-1:0] tag  [0:N-1];
    reg [TW-1:0] src1 [0:N-1];
    reg [TW-1:0] src2 [0:N-1];
    reg [31:0]   addr [0:N-1];     // base register first, full address when aok = 1
    reg [31:0]   imm  [0:N-1];
    reg [31:0]   data [0:N-1];     // store data, or the memory word of a load
    reg [LBUF-1:0] lb_busy, lb_dead;
    reg [AW-1:0]   lb_idx [0:LBUF-1];

    assign full = cnt[AW];
    wire [AW-1:0] tl = hd + cnt[AW-1:0];

    function [3:0] bytes(input [1:0] size, input [1:0] a);
        case (size)
            2'd0: bytes = 4'b0001 << a;
            2'd1: bytes = 4'b0011 << a;
            default: bytes = 4'b1111;
        endcase
    endfunction

    // ---- address generation: the oldest entry whose base register has arrived ----
    integer p, q, i;
    reg [AW-1:0] ix, jx;
    reg          ag_v;
    reg [AW-1:0] ag_i;
    always @(*) begin
        ag_v = 1'b0; ag_i = {AW{1'b0}}; ix = {AW{1'b0}};
        for (p = N - 1; p >= 0; p = p - 1) begin
            ix = hd + p[AW-1:0];
            if ((p[AW:0] < cnt) & rdy1[ix] & ~aok[ix]) begin ag_v = 1'b1; ag_i = ix; end
        end
    end
    wire [31:0] ag_addr = addr[ag_i] + imm[ag_i];
    wire [1:0]  ag_size = f3[ag_i][1:0];
    wire ag_bad = (ag_size[1] & (ag_addr[1:0] != 2'd0)) | (ag_size[0] & ag_addr[0]);

    // ---- choose a load ----
    reg          sel_v, sel_fwd, unknown, hit, whole, hrdy;
    reg [AW-1:0] sel_i, iy;
    reg [31:0]   sel_data, hdata;
    reg [3:0]    lm, sm;
    always @(*) begin
        sel_v = 1'b0; sel_fwd = 1'b0; sel_i = {AW{1'b0}}; sel_data = 32'd0; unknown = 1'b0;
        hit = 1'b0; whole = 1'b0; hrdy = 1'b0; hdata = 32'd0; lm = 4'd0; sm = 4'd0;
        jx = {AW{1'b0}}; iy = {AW{1'b0}};
        for (p = 0; p < N; p = p + 1) begin
            iy = hd + p[AW-1:0];
            if (p[AW:0] < cnt) begin
                if (is_st[iy]) unknown = unknown | ~aok[iy];
                else if (aok[iy] & ~bad[iy] & ~sent[iy] & ~sel_v & ~unknown &
                         (~addr[iy][31] | (tag[iy] == head_tag))) begin   // device region: not early
                    hit = 1'b0; whole = 1'b0; hrdy = 1'b0; hdata = 32'd0;
                    lm = bytes(f3[iy][1:0], addr[iy][1:0]);
                    for (q = 0; q < p; q = q + 1) begin                    // the youngest one wins
                        jx = hd + q[AW-1:0];
                        sm = bytes(f3[jx][1:0], addr[jx][1:0]);
                        if (is_st[jx] & (addr[jx][31:2] == addr[iy][31:2]) & ((sm & lm) != 4'd0)) begin
                            hit = 1'b1; whole = ((lm & ~sm) == 4'd0); hrdy = rdy2[jx];
                            hdata = data[jx] << {addr[jx][1:0], 3'b000};
                        end
                    end
                    if (~hit | (whole & hrdy)) begin
                        sel_v = 1'b1; sel_fwd = hit; sel_i = iy; sel_data = hdata;
                    end
                end
            end
        end
    end

    // ---- memory port: a committing store goes first ----
    reg [2:0] lb_free;
    reg       lb_full;
    always @(*) begin
        lb_free = 3'd0; lb_full = 1'b1;
        for (i = LBUF - 1; i >= 0; i = i - 1)
            if (~lb_busy[i]) begin lb_free = i[2:0]; lb_full = 1'b0; end
    end
    wire ld_req  = sel_v & ~sel_fwd & ~lb_full;
    wire ld_sent = ld_req & ~store_req & dmem_ready;
    assign store_ack  = store_req & dmem_ready;
    assign dmem_valid = store_req | ld_req;
    assign dmem_we    = store_req;
    assign dmem_addr  = store_req ? {addr[hd][31:2], 2'b00} : {addr[sel_i][31:2], 2'b00};
    assign dmem_wdata = data[hd] << {addr[hd][1:0], 3'b000};
    assign dmem_wstrb = store_req ? bytes(f3[hd][1:0], addr[hd][1:0]) : 4'd0;
    assign dmem_id    = lb_free;

    // ---- load result: pick the bytes and extend the sign ----
    reg [AW-1:0] iz, res_i;
    reg [31:0]   w;
    always @(*) begin
        ld_valid = 1'b0; res_i = {AW{1'b0}}; iz = {AW{1'b0}};
        for (p = N - 1; p >= 0; p = p - 1) begin
            iz = hd + p[AW-1:0];
            if ((p[AW:0] < cnt) & ~is_st[iz] & got[iz] & ~fin[iz]) begin ld_valid = 1'b1; res_i = iz; end
        end
        ld_tag = tag[res_i]; ld_exc = bad[res_i];
        w = data[res_i] >> {addr[res_i][1:0], 3'b000};
        case (f3[res_i])
            3'd0: ld_data = {{24{w[7]}}, w[7:0]};
            3'd1: ld_data = {{16{w[15]}}, w[15:0]};
            3'd4: ld_data = {24'd0, w[7:0]};
            3'd5: ld_data = {16'd0, w[15:0]};
            default: ld_data = w;
        endcase
        if (ld_exc) ld_data = addr[res_i];          // becomes mtval
    end

    // ---- tell the reorder buffer that a store is complete ----
    reg [AW-1:0] iw, rep_i;
    always @(*) begin
        st_valid = 1'b0; rep_i = {AW{1'b0}}; iw = {AW{1'b0}};
        for (p = N - 1; p >= 0; p = p - 1) begin
            iw = hd + p[AW-1:0];
            if ((p[AW:0] < cnt) & is_st[iw] & aok[iw] & rdy2[iw] & ~fin[iw]) begin st_valid = 1'b1; rep_i = iw; end
        end
        st_tag = tag[rep_i]; st_exc = bad[rep_i]; st_addr = addr[rep_i];
    end

    // ---- squash: the survivors are the oldest entries, so only the count changes ----
    wire [TW-1:0] kill_age = kill_tag - head_tag;
    reg  [N-1:0]  young;
    reg  [AW:0]   keep;
    reg  [AW-1:0] iv;
    always @(*) begin
        keep = {AW+1{1'b0}}; iv = {AW{1'b0}};
        for (i = 0; i < N; i = i + 1) young[i] = ((tag[i] - head_tag) > kill_age);
        for (p = 0; p < N; p = p + 1) begin
            iv = hd + p[AW-1:0];
            if ((p[AW:0] < cnt) & ~young[iv]) keep = keep + {{AW{1'b0}}, 1'b1};
        end
    end

    always @(posedge clk) begin
        if (rst | flush) begin
            hd <= {AW{1'b0}}; cnt <= {AW+1{1'b0}};
        end else begin
            hd  <= hd + {{AW-1{1'b0}}, pop};
            cnt <= (kill ? keep : cnt) + {{AW{1'b0}}, al_valid} - {{AW{1'b0}}, pop};
        end
        // operands arriving on the bus
        if (cdb_valid) for (i = 0; i < N; i = i + 1) begin
            if (~rdy1[i] & (src1[i] == cdb_tag)) begin rdy1[i] <= 1'b1; addr[i] <= cdb_data; end
            if (~rdy2[i] & (src2[i] == cdb_tag)) begin rdy2[i] <= 1'b1; data[i] <= cdb_data; end
        end
        if (ag_v) begin
            addr[ag_i] <= ag_addr; aok[ag_i] <= 1'b1; bad[ag_i] <= ag_bad;
            if (ag_bad) got[ag_i] <= 1'b1;          // nothing to read, report the exception
        end
        if (sel_v & sel_fwd) begin data[sel_i] <= sel_data; got[sel_i] <= 1'b1; sent[sel_i] <= 1'b1; end
        if (ld_sent) sent[sel_i] <= 1'b1;
        if (ld_valid & ld_take) fin[res_i] <= 1'b1;
        if (st_valid) fin[rep_i] <= 1'b1;
        // answers from memory; those of squashed loads are dropped
        for (i = 0; i < LBUF; i = i + 1) begin
            if (rst) begin lb_busy[i] <= 1'b0; lb_dead[i] <= 1'b0; end
            else if (ld_sent & (lb_free == i[2:0])) begin
                lb_busy[i] <= 1'b1; lb_idx[i] <= sel_i;
                lb_dead[i] <= flush | (kill & young[sel_i]);
            end else if (dmem_rvalid & (dmem_rid == i[2:0])) begin
                lb_busy[i] <= 1'b0;
                if (~lb_dead[i]) begin data[lb_idx[i]] <= dmem_rdata; got[lb_idx[i]] <= 1'b1; end
            end else if (flush | (kill & young[lb_idx[i]])) lb_dead[i] <= 1'b1;
        end
        if (al_valid) begin
            is_st[tl] <= al_store; f3[tl] <= al_f3; imm[tl] <= al_imm; tag[tl] <= al_tag;
            rdy1[tl] <= al_rdy1; src1[tl] <= al_src1; addr[tl] <= al_val1;
            rdy2[tl] <= al_rdy2 | ~al_store; src2[tl] <= al_src2; data[tl] <= al_val2;
            aok[tl] <= 1'b0; bad[tl] <= 1'b0; sent[tl] <= 1'b0; got[tl] <= 1'b0; fin[tl] <= 1'b0;
        end
    end
endmodule
