// Adder / subtractor with flags and an exchangeable carry network.
//   sub = 0:  {cout, sum} = a + b + cin
//   sub = 1:  {cout, sum} = a + ~b + cin      (cin = 1 gives a - b, cout = 1 means "no borrow")
//
// ARCH: 0 ripple, 1 carry-skip, 2 carry-select, 3 Sklansky, 4 Kogge-Stone, 5 Brent-Kung,
//       6 Han-Carlson, 7 Ladner-Fischer, 8 Knowles
// PIPE: registers = latency in clocks. 0 none, 1 output, 2 input + output,
//       3 input + middle of the carry network + output
module prefix_adder #(
    parameter W    = 32,
    parameter ARCH = 4,
    parameter PIPE = 1,
    parameter KF   = 1,     // Knowles: 2^KF columns share a wire
    parameter B    = 4      // block size of carry-skip and carry-select
) (
    input              clk,
    input              rst_n,       // clears only the valid bits
    input              in_valid,
    input      [W-1:0] a, b,
    input              cin, sub,
    output             out_valid,
    output     [W-1:0] sum,
    output             cout,        // carry out of the top bit
    output             ovf,         // signed overflow
    output             zero         // sum == 0, worked out WITHOUT waiting for the carries
);
    // ---- optional input register ----
    wire [W-1:0] a0, b0;
    wire         cin0, v0;
    wire [W-1:0] bx = b ^ {W{sub}};
    generate
        if (PIPE >= 2) begin : g_in
            reg [W-1:0] aq, bq;
            reg         cq, vq;
            always @(posedge clk) begin aq <= a; bq <= bx; cq <= cin; end
            always @(posedge clk or negedge rst_n)
                if (!rst_n) vq <= 1'b0; else vq <= in_valid;
            assign {a0, b0, cin0, v0} = {aq, bq, cq, vq};
        end else begin : g_in
            assign {a0, b0, cin0, v0} = {a, bx, cin, in_valid};
        end
    endgenerate

    // ---- step 1: generate and propagate of every bit ----
    wire [W-1:0] p = a0 ^ b0;
    wire [W-1:0] t = a0 | b0;
    wire [W-1:0] gb = a0 & b0;
    // bit 0 takes the carry-in directly. The network stays W wide and needs no extra level.
    wire [W-1:0] gin = gb | {{(W-1){1'b0}}, p[0] & cin0};

    // The sum is 0 exactly when every carry equals p. In that case the carry out of bit i-1
    // is simply a|b of that bit, so each bit can check itself. No carry chain is needed.
    wire z = (p == ((t << 1) | {{(W-1){1'b0}}, cin0}));

    // ---- step 2: all carries ----
    wire [W-1:0] c;
    generate
        if (ARCH >= 3) begin : g_prefix
            prefix_net #(.W(W), .ARCH(ARCH), .KF(KF), .REG(PIPE >= 3)) u_net (.clk(clk), .g(gin), .p(p), .c(c));
        end else begin : g_simple
            simple_net #(.W(W), .ARCH(ARCH), .B(B), .REG(PIPE >= 3)) u_net (.clk(clk), .g(gin), .p(p), .c(c));
        end
    endgenerate

    // ---- what has to travel next to the carry network ----
    wire [W-1:0] p1;
    wire         cin1, z1, v1;
    generate
        if (PIPE >= 3) begin : g_mid
            reg [W-1:0] pq;
            reg         cq, zq, vq;
            always @(posedge clk) begin pq <= p; cq <= cin0; zq <= z; end
            always @(posedge clk or negedge rst_n)
                if (!rst_n) vq <= 1'b0; else vq <= v0;
            assign {p1, cin1, z1, v1} = {pq, cq, zq, vq};
        end else begin : g_mid
            assign {p1, cin1, z1, v1} = {p, cin0, z, v0};
        end
    endgenerate

    // ---- step 3: sum and flags ----
    wire [W:0]   cc = {c, cin1};                    // cc[i] = carry INTO bit i
    wire [W-1:0] s  = p1 ^ cc[W-1:0];
    wire         o  = cc[W] ^ cc[W-1];
    generate
        if (PIPE >= 1) begin : g_out
            reg [W-1:0] sq;
            reg         cq, oq, zq, vq;
            always @(posedge clk) begin sq <= s; cq <= cc[W]; oq <= o; zq <= z1; end
            always @(posedge clk or negedge rst_n)
                if (!rst_n) vq <= 1'b0; else vq <= v1;
            assign {sum, cout, ovf, zero, out_valid} = {sq, cq, oq, zq, vq};
        end else begin : g_out
            assign {sum, cout, ovf, zero, out_valid} = {s, cc[W], o, z1, v1};
        end
    endgenerate
endmodule
