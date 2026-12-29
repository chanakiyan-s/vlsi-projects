// Store-and-forward packet FIFO that can take a packet back.
//
// Beats are written speculatively. The packet becomes visible to the reader only
// when its last beat arrives with wr_drop = 0 (commit). If wr_drop = 1, or if the
// memory filled up at any point in the packet, the write pointer rewinds and the
// packet leaves no trace. The write side can therefore never be stalled.
//
// Four pointers, always in this order:  rel <= rd <= commit <= wr
//   rel    : beats that have left on m_axis; this is what frees memory
//   rd     : beats fetched from the RAM (up to 3 ahead of rel)
//   commit : end of the last good packet
//   wr     : next speculative write
module axis_pkt_fifo #(
    parameter DW = 32,
    parameter AW = 9                          // depth = 2**AW beats
) (
    input  wire            clk,
    input  wire            rst_n,
    // write side: no ready
    input  wire            wr_valid,
    input  wire [DW-1:0]   wr_data,
    input  wire [DW/8-1:0] wr_keep,
    input  wire            wr_last,
    input  wire            wr_drop,           // looked at with wr_last only
    // one-cycle events, one clock after the last beat was written
    output reg             evt_commit,
    output reg             evt_drop,          // dropped because of wr_drop
    output reg             evt_ovf,           // dropped because memory was full
    output wire [AW:0]     level,             // beats held, including speculative ones
    // read side: AXI4-Stream
    output wire            m_valid,
    input  wire            m_ready,
    output wire [DW-1:0]   m_data,
    output wire [DW/8-1:0] m_keep,
    output wire            m_last
);
    localparam W = DW + DW/8 + 1;
    localparam [AW:0] ONE = 1;

    reg [AW:0]  wr_ptr, commit_ptr, rd_ptr, rel_ptr;
    reg         bad;                          // this packet has already overflowed

    assign level = wr_ptr - rel_ptr;
    wire full  = level[AW];                   // level == 2**AW
    wire store = wr_valid && !full && !bad;
    wire lost  = full || bad;

    always @(posedge clk) begin
        if (!rst_n) begin
            wr_ptr     <= 0;
            commit_ptr <= 0;
            bad        <= 1'b0;
            evt_commit <= 1'b0;
            evt_drop   <= 1'b0;
            evt_ovf    <= 1'b0;
        end else begin
            evt_commit <= wr_valid && wr_last && !lost && !wr_drop;
            evt_drop   <= wr_valid && wr_last && !lost &&  wr_drop;
            evt_ovf    <= wr_valid && wr_last &&  lost;
            if (wr_valid && wr_last) begin
                bad <= 1'b0;
                if (lost || wr_drop)
                    wr_ptr <= commit_ptr;     // rewind
                else begin
                    wr_ptr     <= wr_ptr + ONE;
                    commit_ptr <= wr_ptr + ONE;
                end
            end else if (store)
                wr_ptr <= wr_ptr + ONE;
            else if (wr_valid)
                bad <= 1'b1;
        end
    end

    // ---- memory: read and write never touch the same address, because rd < commit <= wr ----
    wire [W-1:0] q;
    reg          q_valid;
    wire         skid_ready;
    wire         fetch = (rd_ptr != commit_ptr) && (!q_valid || skid_ready);

    sdp_ram #(.W(W), .AW(AW)) u_ram (
        .clk(clk),
        .we(store), .waddr(wr_ptr[AW-1:0]), .wdata({wr_last, wr_keep, wr_data}),
        .re(fetch), .raddr(rd_ptr[AW-1:0]), .rdata(q)
    );

    always @(posedge clk) begin
        if (!rst_n) begin
            rd_ptr  <= 0;
            rel_ptr <= 0;
            q_valid <= 1'b0;
        end else begin
            if (fetch)              rd_ptr  <= rd_ptr + ONE;
            if (m_valid && m_ready) rel_ptr <= rel_ptr + ONE;
            if (fetch)              q_valid <= 1'b1;
            else if (skid_ready)    q_valid <= 1'b0;
        end
    end

    axis_skid_buffer #(.W(W)) u_out (
        .clk(clk), .rst_n(rst_n),
        .s_valid(q_valid), .s_ready(skid_ready), .s_data(q),
        .m_valid(m_valid), .m_ready(m_ready), .m_data({m_last, m_keep, m_data})
    );
endmodule
