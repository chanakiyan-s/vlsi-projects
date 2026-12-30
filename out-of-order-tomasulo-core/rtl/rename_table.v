// Register alias table (RAT). For each register: is the newest value still being computed,
// and by which reorder buffer entry? Holds a checkpoint per unresolved branch.
module rename_table #(
    parameter TW = 4,
    parameter CKPTS = 4            // 0: no checkpoints, branches recover at commit
) (
    input  wire          clk,
    input  wire          rst,
    // read at dispatch
    input  wire [4:0]    rs1,
    input  wire [4:0]    rs2,
    output wire          busy1,
    output wire [TW-1:0] tag1,
    output wire          busy2,
    output wire [TW-1:0] tag2,
    // rename the destination
    input  wire          ren_we,
    input  wire [4:0]    ren_rd,
    input  wire [TW-1:0] ren_tag,
    // the value moves to the register file at commit
    input  wire          com_we,
    input  wire [4:0]    com_rd,
    input  wire [TW-1:0] com_tag,
    // checkpoints
    input  wire          ck_take,
    input  wire [TW-1:0] ck_tag,   // the branch that owns the checkpoint
    output reg  [2:0]    ck_id,
    output reg           ck_full,
    input  wire          res_valid, // branch resolved
    input  wire [2:0]    res_id,
    input  wire          res_miss,  // mispredicted: go back to its checkpoint
    input  wire [TW-1:0] res_tag,
    input  wire [TW-1:0] head,
    input  wire          flush
);
    localparam CN = (CKPTS == 0) ? 1 : CKPTS;
    reg [31:0]   busy;
    reg [TW-1:0] tag [0:31];
    reg [CN-1:0] ck_used;
    reg [31:0]   ck_busy  [0:CN-1];
    reg [TW-1:0] ck_owner [0:CN-1];
    reg [32*TW-1:0] ck_tags [0:CN-1];

    assign busy1 = busy[rs1];
    assign tag1  = tag[rs1];
    assign busy2 = busy[rs2];
    assign tag2  = tag[rs2];

    integer i, k;
    always @(*) begin
        ck_id = 3'd0; ck_full = 1'b1;
        for (k = CN - 1; k >= 0; k = k - 1)
            if (~ck_used[k]) begin ck_id = k[2:0]; ck_full = 1'b0; end
    end

    // Busy bits after this clock's commit. A register is cleared only if the committing
    // instruction is still its newest writer.
    reg [31:0] live;
    always @(*) begin
        live = busy;
        if (com_we & (tag[com_rd] == com_tag)) live[com_rd] = 1'b0;
    end
    wire [TW-1:0] res_age = res_tag - head;
    reg [31:0]   back_busy;        // the checkpoint to go back to
    reg [32*TW-1:0] back_tags;
    always @(*) begin
        back_busy = 32'd0; back_tags = {32*TW{1'b0}};
        for (k = 0; k < CN; k = k + 1)
            if (res_id == k[2:0]) begin back_busy = ck_busy[k]; back_tags = ck_tags[k]; end
        // the same rule as for "live", for a commit in the clock of the recovery
        if (com_we & (back_tags[com_rd*TW +: TW] == com_tag)) back_busy[com_rd] = 1'b0;
    end

    always @(posedge clk) begin
        if (rst | flush) begin
            busy <= 32'd0;
            ck_used <= {CN{1'b0}};
        end else begin
            if (res_valid & res_miss) begin
                busy <= back_busy;
                for (i = 0; i < 32; i = i + 1) tag[i] <= back_tags[i*TW +: TW];
            end else begin
                busy <= live;
                if (ren_we) begin busy[ren_rd] <= 1'b1; tag[ren_rd] <= ren_tag; end
            end
            for (k = 0; k < CN; k = k + 1) begin
                if (ck_take & ~ck_full & (ck_id == k[2:0])) begin
                    ck_used[k] <= 1'b1; ck_owner[k] <= ck_tag; ck_busy[k] <= live;
                    for (i = 0; i < 32; i = i + 1) ck_tags[k][i*TW +: TW] <= tag[i];
                end else begin
                    // Commits must also reach the saved copies. Otherwise a copy would point
                    // to a buffer entry that now belongs to another instruction.
                    if (com_we & (ck_tags[k][com_rd*TW +: TW] == com_tag)) ck_busy[k][com_rd] <= 1'b0;
                    if (res_valid & ((res_id == k[2:0]) |
                                     (res_miss & ((ck_owner[k] - head) > res_age)))) ck_used[k] <= 1'b0;
                end
            end
        end
    end
endmodule
