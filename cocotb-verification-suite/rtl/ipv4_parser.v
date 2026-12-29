// Reads the IPv4 header as it streams past, one 32-bit beat per cycle.
// Byte 0 of the packet is data[7:0] of the first beat (AXI4-Stream order).
// All outputs are valid in the cycle after the last beat ("done").
module ipv4_parser (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        valid,
    input  wire [31:0] data,
    input  wire [3:0]  keep,
    input  wire        last,
    input  wire        err,                   // MAC error, looked at with last only
    output reg         in_pkt,                // between the first and the last beat
    output reg         done,
    output reg         mac_err,
    output wire        malformed,
    output wire        csum_bad,
    output reg  [31:0] dst_ip,
    output reg  [7:0]  proto,
    output reg  [15:0] dst_port,
    output wire        has_port,
    output reg  [16:0] n_bytes
);
    // network byte order: the first byte on the wire is the most significant
    wire [31:0] be    = {data[7:0], data[15:8], data[23:16], data[31:24]};
    wire        first = !in_pkt;
    wire [2:0]  beat_bytes = {2'b0, keep[0]} + {2'b0, keep[1]} + {2'b0, keep[2]} + {2'b0, keep[3]};

    reg  [4:0]  idx;                          // beat number, stops at 31
    reg  [3:0]  version, ihl;
    reg  [15:0] tot_len;
    reg         frag0;                        // fragment offset is zero
    reg  [20:0] sum;                          // 30 half-words need 21 bits

    wire [4:0]  cur     = first ? 5'd0 : idx;
    wire        in_hdr  = first || (idx < {1'b0, ihl});
    wire [16:0] pair    = {1'b0, be[31:16]} + {1'b0, be[15:0]};
    wire [17:0] n_next  = {1'b0, first ? 17'd0 : n_bytes} + {15'd0, beat_bytes};

    always @(posedge clk) begin
        if (!rst_n) begin
            in_pkt <= 1'b0;
            done   <= 1'b0;
        end else begin
            done <= valid && last;
            if (valid) in_pkt <= !last;
        end
    end

    always @(posedge clk) begin
        if (valid) begin
            mac_err <= err;
            idx     <= (cur == 5'd31) ? 5'd31 : cur + 5'd1;
            n_bytes <= n_next[17] ? 17'h1FFFF : n_next[16:0];   // saturate
            sum     <= (first ? 21'd0 : sum) + (in_hdr ? {4'd0, pair} : 21'd0);
            case (cur)
                5'd0: {version, ihl, tot_len} <= {be[31:24], be[15:0]};
                5'd1: frag0  <= (be[12:0] == 13'd0);
                5'd2: proto  <= be[23:16];
                5'd4: dst_ip <= be;
                default: ;
            endcase
            // first word after the header: source port, destination port
            if (!first && idx == {1'b0, ihl}) dst_port <= be[15:0];
        end
    end

    // ---- results, from registers only ----
    wire [16:0] hdr_bytes = {11'd0, ihl, 2'b00};
    assign malformed = (version != 4'd4) || (ihl < 4'd5) ||
                       ({1'b0, tot_len} < hdr_bytes) ||
                       (n_bytes < {1'b0, tot_len});      // padding after the packet is fine

    // One's complement: add the carries back in. A good header sums to 0xFFFF.
    // The textbook adds twice, because the first addition can carry out again. That
    // is not needed for a check: high*65536 + low is a multiple of 65535 (and not 0)
    // exactly when high + low = 65535, which has no carry.
    wire [16:0] fold = {1'b0, sum[15:0]} + {12'd0, sum[20:16]};
    assign csum_bad  = (fold != 17'h0FFFF);

    // Only the first fragment of a TCP or UDP packet carries port numbers
    assign has_port = frag0 && (proto == 8'd6 || proto == 8'd17) &&
                      ({1'b0, tot_len} >= hdr_bytes + 17'd4);
endmodule
