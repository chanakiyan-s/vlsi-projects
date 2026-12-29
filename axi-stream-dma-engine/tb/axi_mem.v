// AXI4 memory model with adjustable latency, random stalls and error regions.
// 64 KB, placed at BASE. It accepts write data before the write address, answers
// in order, and stores data only when it sends the write response.
`timescale 1ns/1ps
module axi_mem #(
    parameter DATA_W = 64,
    parameter [31:0] BASE = 32'h1000_0000
)(
    input  wire                clk, rst_n,
    input  wire                arvalid,
    output reg                 arready,
    input  wire [31:0]         araddr,
    input  wire [7:0]          arlen,
    output reg                 rvalid,
    input  wire                rready,
    output reg  [DATA_W-1:0]   rdata,
    output reg  [1:0]          rresp,
    output reg                 rlast,
    input  wire                awvalid,
    output reg                 awready,
    input  wire [31:0]         awaddr,
    input  wire [7:0]          awlen,
    input  wire                wvalid,
    output reg                 wready,
    input  wire [DATA_W-1:0]   wdata,
    input  wire [DATA_W/8-1:0] wstrb,
    input  wire                wlast,
    output reg                 bvalid,
    input  wire                bready,
    output reg  [1:0]          bresp
);
    localparam B = DATA_W / 8;
    reg [7:0] mem [0:65535];
    // stall probabilities in percent, latencies in clocks
    integer s_ar = 0, s_r = 0, s_aw = 0, s_w = 0, s_b = 0, lat_r = 2, lat_b = 2;
    reg     hold_ar = 0, hold_aw = 0, hold_w = 0, hold_b = 0;   // 1 = stop completely
    // accesses to words in [lo, hi) answer SLVERR
    integer rerr_lo = 0, rerr_hi = 0, werr_lo = 0, werr_hi = 0;
    integer now = 0, n_strb = 0, n_ar = 0, n_aw = 0, n_early_w = 0, out_of_range = 0;

    integer ra[$], rl[$], rt[$];            // read bursts: address, length, time
    integer wa[$], wl[$];                   // write bursts
    integer ld[$];                          // time of each WLAST
    reg [DATA_W-1:0] wdq[$];
    reg [B-1:0]      wsq[$];
    integer r_i = 0, a, i, k;
    reg [DATA_W-1:0] d;
    reg [B-1:0]      s;
    reg              e;

    function pct(input integer p);
        pct = ($urandom_range(99) < p);
    endfunction

    always @(posedge clk) begin
        now = now + 1;
        if (!rst_n) begin
            arready <= 0; rvalid <= 0; awready <= 0; wready <= 0; bvalid <= 0;
            rlast <= 0; r_i = 0;
            ra.delete(); rl.delete(); rt.delete(); wa.delete(); wl.delete(); ld.delete();
            wdq.delete(); wsq.delete();
        end else begin
            // addresses
            if (arvalid && arready) begin
                if (araddr[31:16] !== BASE[31:16]) out_of_range = out_of_range + 1;
                ra.push_back({16'd0, araddr[15:0]}); rl.push_back(arlen + 1); rt.push_back(now + lat_r);
                n_ar = n_ar + 1;
            end
            if (awvalid && awready) begin
                if (awaddr[31:16] !== BASE[31:16]) out_of_range = out_of_range + 1;
                wa.push_back({16'd0, awaddr[15:0]}); wl.push_back(awlen + 1);
                n_aw = n_aw + 1;
            end
            arready <= !hold_ar && !pct(s_ar) && ra.size() < 60;
            awready <= !hold_aw && !pct(s_aw) && wa.size() < 60;
            // write data
            if (wvalid && wready) begin
                wdq.push_back(wdata); wsq.push_back(wstrb);
                if (wlast) ld.push_back(now + lat_b);
                if (ld.size() > wa.size()) n_early_w = n_early_w + 1;
            end
            wready <= !hold_w && !pct(s_w);
            // read data
            if (!rvalid || rready) begin
                rvalid <= 0; rlast <= 0; rdata <= {DATA_W{1'bx}}; rresp <= 2'bxx;
                if (ra.size() != 0 && rt[0] <= now && !pct(s_r)) begin
                    a = ra[0] + r_i * B;
                    for (i = 0; i < B; i = i + 1) d[8*i +: 8] = mem[(a + i) & 65535];
                    rvalid <= 1;
                    rdata  <= d;
                    rresp  <= (a >= rerr_lo && a < rerr_hi) ? 2'b10 : 2'b00;
                    rlast  <= (r_i == rl[0] - 1);
                    r_i = r_i + 1;
                    if (r_i == rl[0]) begin
                        r_i = 0;
                        k = ra.pop_front(); k = rl.pop_front(); k = rt.pop_front();
                    end
                end
            end
            // write response
            if (!bvalid || bready) begin
                bvalid <= 0; bresp <= 2'bxx;
                if (wa.size() != 0 && ld.size() != 0 && ld[0] <= now && !hold_b && !pct(s_b)) begin
                    e = 0;
                    for (k = 0; k < wl[0]; k = k + 1) begin
                        a = wa[0] + k * B;
                        d = wdq.pop_front(); s = wsq.pop_front();
                        if (a >= werr_lo && a < werr_hi) e = 1;
                        for (i = 0; i < B; i = i + 1)
                            if (s[i]) begin
                                mem[(a + i) & 65535] = d[8*i +: 8];
                                n_strb = n_strb + 1;
                            end
                    end
                    k = wa.pop_front(); k = wl.pop_front(); k = ld.pop_front();
                    bvalid <= 1;
                    bresp  <= e ? 2'b10 : 2'b00;
                end
            end
        end
    end
endmodule
