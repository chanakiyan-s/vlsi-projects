// AXI4-Lite registers, command queues, completion queues and interrupts.
//
//  0x00 MM2S_CTRL    [0] run  [1] irq on completion  [2] irq on error
//                    [11:8] completions to collect before the interrupt
//  0x04 MM2S_STATUS  [0] idle  [1] bus quiet  [2] completion waiting
//                    [3] bad command (write 1 to clear)  [4] transfer error (write 1 to clear)
//                    [12:8] free command places  [20:16] completions waiting
//  0x08 MM2S_ADDR    byte address
//  0x0C MM2S_LEN     [LEN_W-1:0] bytes  [31] end of packet. Writing it starts the command.
//  0x10 MM2S_CPL     reading takes the oldest completion:
//                    [23:0] bytes  [24] valid  [25] end of packet  [26] bus error
//                    [27] TKEEP error  [28] TUSER
//  0x20..0x30        the same for S2MM
//  0x40 CONFIG       [7:0] bytes per word  [16:8] MAX_BURST  [23:20] log2 of the queue depth
module dma_regs #(
    parameter ADDR_W    = 32,
    parameter DATA_W    = 64,
    parameter LEN_W     = 24,
    parameter MAX_BURST = 16,
    parameter Q_AW      = 2                 // 1..4
)(
    input  wire              clk,
    input  wire              rst_n,
    // AXI4-Lite slave
    input  wire              s_awvalid,
    output wire              s_awready,
    input  wire [6:0]        s_awaddr,
    input  wire              s_wvalid,
    output wire              s_wready,
    input  wire [31:0]       s_wdata,
    input  wire [3:0]        s_wstrb,
    output reg               s_bvalid,
    input  wire              s_bready,
    output reg  [1:0]        s_bresp,
    input  wire              s_arvalid,
    output wire              s_arready,
    input  wire [6:0]        s_araddr,
    output reg               s_rvalid,
    input  wire              s_rready,
    output reg  [31:0]       s_rdata,
    output reg  [1:0]        s_rresp,
    // channels, index 0 = MM2S, 1 = S2MM
    output wire [1:0]          run,
    input  wire [1:0]          quiet,
    output wire [1:0]          cmd_valid,
    input  wire [1:0]          cmd_ready,
    output wire [2*ADDR_W-1:0] cmd_addr,
    output wire [2*LEN_W-1:0]  cmd_len,
    output wire [1:0]          cmd_eop,
    input  wire [1:0]          cpl_valid,
    input  wire [2*LEN_W-1:0]  cpl_len,
    input  wire [7:0]          cpl_flags,   // per channel {user, keep error, bus error, eop}
    output reg  [1:0]          irq
);
    localparam BW = $clog2(DATA_W / 8);
    localparam [1:0] OKAY = 2'b00, SLVERR = 2'b10;

    // ------------------------------------------------------------- write port
    // AW and W may come in any order, so each has its own holding register.
    reg        aw_h, w_h;
    reg [6:0]  aw;
    reg [31:0] wd;
    reg [3:0]  ws;
    assign s_awready = !aw_h;
    assign s_wready  = !w_h;
    wire do_wr = aw_h && w_h && (!s_bvalid || s_bready);
    wire wr_ok = (&ws) && (aw[1:0] == 0) && !aw[6] && (aw[4:2] <= 3'd3);

    always @(posedge clk)
        if (!rst_n) begin
            aw_h     <= 1'b0;
            w_h      <= 1'b0;
            s_bvalid <= 1'b0;
        end else begin
            if (s_bready) s_bvalid <= 1'b0;
            if (do_wr) begin
                aw_h     <= 1'b0;
                w_h      <= 1'b0;
                s_bvalid <= 1'b1;
            end
            if (s_awvalid && s_awready) aw_h <= 1'b1;
            if (s_wvalid  && s_wready)  w_h  <= 1'b1;
        end
    always @(posedge clk) begin
        if (s_awvalid && s_awready) aw <= s_awaddr;
        if (s_wvalid  && s_wready)  {ws, wd} <= {s_wstrb, s_wdata};
        if (do_wr) s_bresp <= wr_ok ? OKAY : SLVERR;
    end

    // -------------------------------------------------------------- read port
    wire        do_rd = s_arvalid && s_arready;
    wire [31:0] rd_ch [0:1];
    wire [31:0] cfg   = (32'(Q_AW) << 20) | (32'(MAX_BURST) << 8) | 32'(DATA_W / 8);
    wire        is_cfg = (s_araddr == 7'h40);
    wire        rd_ok  = is_cfg || (s_araddr[1:0] == 0 && !s_araddr[6] && s_araddr[4:2] <= 3'd4);
    assign s_arready = !s_rvalid || s_rready;
    always @(posedge clk)
        if (!rst_n)        s_rvalid <= 1'b0;
        else if (do_rd)    s_rvalid <= 1'b1;
        else if (s_rready) s_rvalid <= 1'b0;
    always @(posedge clk)
        if (do_rd) begin
            s_rdata <= is_cfg ? cfg : rd_ok ? rd_ch[s_araddr[5]] : 32'd0;
            s_rresp <= rd_ok ? OKAY : SLVERR;
        end

    // --------------------------------------------------------- the two channels
    genvar c;
    generate
        for (c = 0; c < 2; c = c + 1) begin : g_ch
            reg               r_run, en_done, en_err, bad_cmd, xfer_err;
            reg  [3:0]        thr;
            reg  [ADDR_W-1:0] r_addr;
            // A command holds its place until software has read its completion.
            // That is why the completion queue can never overflow.
            reg  [Q_AW:0]     held, done;
            wire [Q_AW:0]     free = {1'b1, {Q_AW{1'b0}}} - held;

            wire hit    = do_wr && wr_ok && (aw[5] == c[0]);
            wire w_ctrl = hit && (aw[4:2] == 3'd0);
            wire w_stat = hit && (aw[4:2] == 3'd1);
            wire w_addr = hit && (aw[4:2] == 3'd2);
            wire w_len  = hit && (aw[4:2] == 3'd3);

            // Refuse what the channel can't do
            wire [ADDR_W:0] last = {1'b0, r_addr} + {{(ADDR_W+1-LEN_W){1'b0}}, wd[LEN_W-1:0]} - 1'b1;
            wire whole = (wd[BW-1:0] == 0);
            wire len_ok = (wd[LEN_W-1:0] != 0) && (wd[30:0] >> LEN_W == 0) && !last[ADDR_W]
                          && (whole || (c == 0 && wd[31]));
            wire start  = w_len && len_ok && (free != 0);

            wire q_empty, d_empty;
            sync_fifo #(.W(ADDR_W+LEN_W+1), .AW(Q_AW)) u_cmd (
                .clk(clk), .rst_n(rst_n), .wr(start), .wdata({wd[31], wd[LEN_W-1:0], r_addr}),
                .rd(cmd_valid[c] && cmd_ready[c]),
                .rdata({cmd_eop[c], cmd_len[c*LEN_W +: LEN_W], cmd_addr[c*ADDR_W +: ADDR_W]}),
                .empty(q_empty), .full(), .level());
            assign cmd_valid[c] = !q_empty;
            assign run[c]       = r_run;

            wire [LEN_W+3:0] d_out;
            wire take = do_rd && rd_ok && !is_cfg && (s_araddr[5] == c[0])
                        && (s_araddr[4:2] == 3'd4) && !d_empty;
            sync_fifo #(.W(LEN_W+4), .AW(Q_AW)) u_cpl (
                .clk(clk), .rst_n(rst_n), .wr(cpl_valid[c]),
                .wdata({cpl_flags[4*c +: 4], cpl_len[c*LEN_W +: LEN_W]}),
                .rd(take), .rdata(d_out), .empty(d_empty), .full(), .level());

            wire new_err = cpl_valid[c] && (cpl_flags[4*c+1] || cpl_flags[4*c+2]);
            always @(posedge clk)
                if (!rst_n) begin
                    {r_run, en_done, en_err, bad_cmd, xfer_err} <= 5'd0;
                    thr    <= 4'd0;
                    r_addr <= 0;
                    held   <= 0;
                    done   <= 0;
                    irq[c] <= 1'b0;
                end else begin
                    if (w_ctrl) {thr, en_err, en_done, r_run} <= {wd[11:8], wd[2:0]};
                    if (w_addr) r_addr <= wd[ADDR_W-1:0];
                    // a new error wins over the clear in the same clock
                    bad_cmd  <= (w_len && !start) || (bad_cmd  && !(w_stat && wd[3]));
                    xfer_err <= new_err           || (xfer_err && !(w_stat && wd[4]));
                    held <= held + {{Q_AW{1'b0}}, start}        - {{Q_AW{1'b0}}, take};
                    done <= done + {{Q_AW{1'b0}}, cpl_valid[c]} - {{Q_AW{1'b0}}, take};
                    irq[c] <= (en_done && (done != 0) && ({{(4-Q_AW){1'b0}}, done} >= {1'b0, thr}))
                              || (en_err && (bad_cmd || xfer_err));
                end

            reg [31:0] r;
            always @* begin
                r = 32'd0;
                case (s_araddr[4:2])
                    3'd0: r[11:0] = {thr, 5'd0, en_err, en_done, r_run};
                    3'd1: begin
                        r[4:0] = {xfer_err, bad_cmd, !d_empty, quiet[c], held == done};
                        r[8  +: Q_AW+1] = free;
                        r[16 +: Q_AW+1] = done;
                    end
                    3'd2: r[ADDR_W-1:0] = r_addr;
                    3'd4: if (!d_empty) begin
                        r[LEN_W-1:0] = d_out[LEN_W-1:0];
                        r[28:24]     = {d_out[LEN_W +: 4], 1'b1};
                    end
                    default: ;
                endcase
            end
            assign rd_ch[c] = r;
        end
    endgenerate
endmodule
