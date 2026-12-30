// Restoring divider, one bit per clock. One operation at a time, result after 33 clocks.
module div_unit #(parameter TW = 4) (
    input  wire          clk,
    input  wire          rst,
    input  wire          start,
    output wire          ready,
    input  wire [1:0]    op,        // funct3[1:0]: DIV, DIVU, REM, REMU
    input  wire [31:0]   a,
    input  wire [31:0]   b,
    input  wire [TW-1:0] tag,
    input  wire          flush,
    input  wire          kill,
    input  wire [TW-1:0] kill_tag,
    input  wire [TW-1:0] head,
    output wire          out_valid,
    output wire [TW-1:0] out_tag,
    output wire [31:0]   out_data,
    input  wire          out_take
);
    reg busy;
    reg [5:0]  cnt;                 // steps left
    reg [31:0] q, r, d;
    reg neg_q, neg_r, want_r;
    reg [TW-1:0] t;
    assign ready     = ~busy;
    assign out_valid = busy & (cnt == 6'd0);
    assign out_tag   = t;
    wire [TW-1:0] ka = kill_tag - head;
    wire [TW-1:0] ds = tag - head, dt = t - head;
    wire kill_in  = flush | (kill & (ds > ka));
    wire kill_run = flush | (kill & (dt > ka));
    wire sa = ~op[0] & a[31];
    wire sb = ~op[0] & b[31];
    wire [32:0] sh  = {r, q[31]};
    wire [32:0] sub = sh - {1'b0, d};

    always @(posedge clk) begin
        if (rst) busy <= 1'b0;
        else if (~busy) busy <= start & ~kill_in;
        else if (kill_run | out_take) busy <= 1'b0;
        if (~busy) begin
            t <= tag; cnt <= 6'd32; r <= 32'd0;
            q <= sa ? -a : a;
            d <= sb ? -b : b;
            neg_q  <= (sa ^ sb) & (b != 32'd0);     // x / 0 must stay all ones
            neg_r  <= sa;
            want_r <= op[1];
        end else if (cnt != 6'd0) begin
            cnt <= cnt - 6'd1;
            q <= {q[30:0], ~sub[32]};
            r <= sub[32] ? sh[31:0] : sub[31:0];
        end
    end
    wire [31:0] m = want_r ? r : q;
    assign out_data = (want_r ? neg_r : neg_q) ? -m : m;
endmodule
