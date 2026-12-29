`timescale 1ns/1ps
// =============================================================================
// APB side of the bridge: IDLE -> SETUP -> ACCESS. All APB outputs are flops and
// change only when pclken is high, so they are synchronous to PCLK.
// The output registers also serve as the one-entry buffer for posted writes.
// =============================================================================
module apb_master_if #(
    parameter NSLV    = 4,
    parameter TIMEOUT = 0
) (
    input  wire               hclk, hresetn, pclken,
    output wire               can_load,
    input  wire               start,
    input  wire [NSLV-1:0]    st_sel,
    input  wire [31:0]        st_addr,
    input  wire               st_write,
    input  wire [31:0]        st_wdata,
    input  wire [3:0]         st_strb,
    input  wire [2:0]         st_prot,
    input  wire               st_posted,
    output wire               fin, fin_err, fin_posted,
    output wire [31:0]        rdata,
    output reg  [NSLV-1:0]    psel,
    output reg                penable,
    output reg  [31:0]        paddr,
    output reg                pwrite,
    output reg  [31:0]        pwdata,
    output reg  [3:0]         pstrb,
    output reg  [2:0]         pprot,
    input  wire [NSLV-1:0]    pready,
    input  wire [32*NSLV-1:0] prdata,
    input  wire [NSLV-1:0]    pslverr,
    output reg                bwerr,
    output reg  [31:0]        bwerr_addr,
    input  wire               bwerr_clr
);
    // The state needs no extra flops: idle = no PSEL, setup = PSEL without PENABLE.
    wire busy = |psel;
    reg  posted;

    // Only the selected slave may answer. The others can drive anything.
    wire sel_ready = |(psel & pready);
    wire sel_err   = |(psel & pslverr);
    wire timed_out;

    assign fin        = pclken && penable && (sel_ready || timed_out);
    assign fin_err    = sel_ready ? sel_err : 1'b1;
    assign fin_posted = posted;
    assign can_load   = pclken && (!busy || fin);    // back-to-back: no idle cycle

    reg [31:0] mux;
    integer i;
    always @* begin
        mux = 32'd0;
        for (i = 0; i < NSLV; i = i + 1) mux = mux | (prdata[32*i +: 32] & {32{psel[i]}});
    end
    assign rdata = pwrite ? 32'd0 : mux;

    always @(posedge hclk or negedge hresetn)
        if (!hresetn) begin
            psel <= {NSLV{1'b0}}; penable <= 1'b0; paddr <= 32'd0; pwrite <= 1'b0;
            pwdata <= 32'd0; pstrb <= 4'd0; pprot <= 3'd0; posted <= 1'b0;
        end else if (can_load) begin
            penable <= 1'b0;
            psel    <= start ? st_sel : {NSLV{1'b0}};
            if (start) begin                 // the bus keeps its value when idle
                paddr <= st_addr; pwrite <= st_write; pstrb <= st_strb; pprot <= st_prot;
                posted <= st_posted;
                if (st_write) pwdata <= st_wdata;
            end
        end else if (pclken) penable <= 1'b1;  // SETUP -> ACCESS, or stay in ACCESS

    // ---------------- watchdog ----------------
    generate if (TIMEOUT > 0) begin : g_tmo
        localparam CW = $clog2(TIMEOUT + 1);
        localparam [31:0] LAST = TIMEOUT - 1;
        reg [CW-1:0] cnt;                    // access cycles already spent waiting
        assign timed_out = (cnt == LAST[CW-1:0]);
        always @(posedge hclk or negedge hresetn)
            if (!hresetn)    cnt <= {CW{1'b0}};
            else if (pclken) cnt <= (penable && !fin) ? cnt + 1'b1 : {CW{1'b0}};
    end else begin : g_notmo
        assign timed_out = 1'b0;
    end endgenerate

    // ---------------- posted write errors ----------------
    // Keeps the first failed address until software clears it. If a new error and
    // a clear meet in one cycle, the new error is kept.
    wire late_err = fin && fin_err && posted;
    always @(posedge hclk or negedge hresetn)
        if (!hresetn) begin bwerr <= 1'b0; bwerr_addr <= 32'd0; end
        else if (late_err) begin
            bwerr <= 1'b1;
            if (!bwerr || bwerr_clr) bwerr_addr <= paddr;
        end else if (bwerr_clr) bwerr <= 1'b0;
endmodule
