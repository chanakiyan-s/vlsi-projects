// Reservation station (RS): instructions wait here until both operands have arrived.
// Every entry watches the common data bus. The oldest ready entry is issued.
module reservation_station #(
    parameter N  = 4,              // entries
    parameter PW = 8,              // payload bits
    parameter TW = 4
) (
    input  wire          clk,
    input  wire          rst,
    // dispatch
    input  wire          in_valid,
    output wire          full,
    input  wire [PW-1:0] in_pay,
    input  wire          in_class,   // which of the two resources the instruction needs
    input  wire [TW-1:0] in_tag,
    input  wire          in_rdy1,
    input  wire [TW-1:0] in_src1,
    input  wire [31:0]   in_val1,
    input  wire          in_rdy2,
    input  wire [TW-1:0] in_src2,
    input  wire [31:0]   in_val2,
    // common data bus
    input  wire          cdb_valid,
    input  wire [TW-1:0] cdb_tag,
    input  wire [31:0]   cdb_data,
    // issue
    input  wire [1:0]    class_ok,   // resource free in this clock
    output reg           out_valid,
    output reg  [PW-1:0] out_pay,
    output reg           out_class,
    output reg  [TW-1:0] out_tag,
    output reg  [31:0]   out_val1,
    output reg  [31:0]   out_val2,
    // squash
    input  wire          flush,
    input  wire          kill,
    input  wire [TW-1:0] kill_tag,
    input  wire [TW-1:0] head
);
    reg [N-1:0]  valid, rdy1, rdy2, cls;
    reg [PW-1:0] pay  [0:N-1];
    reg [TW-1:0] tag  [0:N-1];
    reg [TW-1:0] src1 [0:N-1];
    reg [TW-1:0] src2 [0:N-1];
    reg [31:0]   val1 [0:N-1];
    reg [31:0]   val2 [0:N-1];

    assign full = &valid;
    integer i;
    reg [N-1:0]  pick, slot;
    reg [TW-1:0] best;
    always @(*) begin
        // oldest ready entry: the smallest distance from the head of the reorder buffer
        out_valid = 1'b0; best = {TW{1'b0}}; pick = {N{1'b0}};
        out_pay = {PW{1'b0}}; out_class = 1'b0; out_tag = {TW{1'b0}};
        out_val1 = 32'd0; out_val2 = 32'd0;
        for (i = 0; i < N; i = i + 1)
            if (valid[i] & rdy1[i] & rdy2[i] & class_ok[cls[i]] &
                (~out_valid | ((tag[i] - head) < best))) begin
                out_valid = 1'b1; best = tag[i] - head;
                pick = {N{1'b0}}; pick[i] = 1'b1;
                out_pay = pay[i]; out_class = cls[i]; out_tag = tag[i];
                out_val1 = val1[i]; out_val2 = val2[i];
            end
        // first free entry for the new instruction
        slot = ~valid & (valid + {{N-1{1'b0}}, 1'b1});
    end

    wire [TW-1:0] kill_age = kill_tag - head;
    always @(posedge clk) begin
        for (i = 0; i < N; i = i + 1) begin
            if (rst | flush) valid[i] <= 1'b0;
            else if (in_valid & slot[i]) valid[i] <= 1'b1;
            else if (pick[i] | (kill & ((tag[i] - head) > kill_age))) valid[i] <= 1'b0;

            if (in_valid & slot[i]) begin
                pay[i]  <= in_pay;  cls[i]  <= in_class; tag[i]  <= in_tag;
                rdy1[i] <= in_rdy1; src1[i] <= in_src1;  val1[i] <= in_val1;
                rdy2[i] <= in_rdy2; src2[i] <= in_src2;  val2[i] <= in_val2;
            end else if (cdb_valid) begin
                if (~rdy1[i] & (src1[i] == cdb_tag)) begin rdy1[i] <= 1'b1; val1[i] <= cdb_data; end
                if (~rdy2[i] & (src2[i] == cdb_tag)) begin rdy2[i] <= 1'b1; val2[i] <= cdb_data; end
            end
        end
    end
endmodule
