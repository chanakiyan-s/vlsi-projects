// Gradient strength, direction and threshold. Four stages, no multiplier.
//   l1 = 1 : |Gx| + |Gy|
//   l1 = 0 : max(a, a - a/8 + b/2), a = larger and b = smaller of |Gx|, |Gy|.
//            Close to sqrt(Gx^2 + Gy^2).
// Direction of the gradient, rounded to 45 degrees (x to the right, y down):
//   0 = left-right, 1 = towards lower right, 2 = up-down, 3 = towards upper right
module sobel_mag #(parameter DW = 8, CW = DW + 7) (
    input  wire                 clk, rst_n, go,
    input  wire                 in_valid, in_user, in_last,
    input  wire signed [DW+2:0] gx, gy,
    input  wire [CW-1:0]        in_misc,            // {binary, l1, shift[1:0], threshold}
    output reg                  out_valid, out_user, out_last,
    output reg  [DW-1:0]        out_data,
    output reg  [1:0]           out_dir,
    output reg                  out_edge
);
    localparam MW = DW + 3;                         // strength: 0 .. 8*(2^DW - 1)
    reg            v1, v2, v3, u1, u2, u3, e1, e2, e3, neg1, neg2, y_big;
    reg  [CW-1:0]  m1, m2, m3;
    reg  [DW+1:0]  ax, ay, a, b;                    // |Gx|, |Gy| <= 4*(2^DW - 1)
    reg  [MW-1:0]  mag;
    reg  [1:0]     dir;

    // stage 3: estimate the length, compare the slope with tan(22.5) = 53/128.
    // a - a/8 + b/2 is larger than a when b/2 > a/8, so that is tested in parallel.
    wire [MW-1:0] sum = {1'b0, a} + {1'b0, b};
    wire [MW-1:0] est = {1'b0, a} - {4'b0, a[DW+1:3]} + {2'b0, b[DW+1:1]};
    wire          est_big = (b[DW+1:1] > {2'b0, a[DW+1:3]});
    wire [DW+8:0] a53 = {2'b0, a, 5'b0} + {3'b0, a, 4'b0} + {5'b0, a, 2'b0} + {7'b0, a};
    wire          straight = ({b, 7'b0} <= a53);

    // stage 4: scale, saturate, threshold
    wire [MW-1:0] scaled = mag >> m3[MW+1:MW];
    wire          is_edge = (mag >= m3[MW-1:0]);

    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin v1 <= 1'b0; v2 <= 1'b0; v3 <= 1'b0; out_valid <= 1'b0; end
        else if (go) begin v1 <= in_valid; v2 <= v1; v3 <= v2; out_valid <= v3; end

    wire [DW+1:0] nx = -gx[DW+1:0], ny = -gy[DW+1:0];
    always @(posedge clk) if (go) begin
        // stage 1: absolute values
        ax   <= gx[DW+2] ? nx : gx[DW+1:0];
        ay   <= gy[DW+2] ? ny : gy[DW+1:0];
        neg1 <= gx[DW+2] ^ gy[DW+2];
        u1 <= in_user; e1 <= in_last; m1 <= in_misc;
        // stage 2: sort
        y_big <= (ay > ax);
        a     <= (ay > ax) ? ay : ax;
        b     <= (ay > ax) ? ax : ay;
        neg2  <= neg1;
        u2 <= u1; e2 <= e1; m2 <= m1;

        mag <= m2[MW+2] ? sum : est_big ? est : {1'b0, a};
        dir <= straight ? {y_big, 1'b0} : {neg2, 1'b1};
        u3 <= u2; e3 <= e2; m3 <= m2;

        out_data <= m3[MW+3] ? {DW{is_edge}} : (|scaled[MW-1:DW]) ? {DW{1'b1}} : scaled[DW-1:0];
        out_dir  <= dir;
        out_edge <= is_edge;
        out_user <= u3; out_last <= e3;
    end
endmodule
