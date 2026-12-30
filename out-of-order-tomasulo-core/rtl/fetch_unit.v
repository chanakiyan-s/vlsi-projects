// Fetch with a 2-bit branch history table. Jump and branch targets are computed from the
// fetched instruction. After JALR, fetch waits until the jump is executed.
module fetch_unit #(
    parameter BHT_AW = 6,
    parameter RESET_PC = 32'd0
) (
    input  wire        clk,
    input  wire        rst,
    output wire [31:0] imem_addr,
    input  wire [31:0] imem_data,
    input  wire        imem_valid,
    // instruction register towards dispatch
    output reg         ib_valid,
    output reg  [31:0] ib_pc,
    output reg  [31:0] ib_instr,
    output reg         ib_taken,     // predicted taken
    input  wire        ib_take,
    // new program counter
    input  wire        redirect,
    input  wire [31:0] redirect_pc,
    // training at commit, so wrong-path branches never train it
    input  wire        tr_valid,
    input  wire [31:0] tr_pc,
    input  wire        tr_taken
);
    reg [31:0] pc;
    reg        wait_jalr;
    reg [(2<<BHT_AW)-1:0] bht;                    // 2-bit counters: 0, 1 not taken; 2, 3 taken
    wire [1:0] ctr = bht[{pc[BHT_AW+1:2], 1'b0} +: 2];
    wire [31:0] in = imem_data;
    wire is_jal  = (in[6:0] == 7'b1101111);
    wire is_jalr = (in[6:0] == 7'b1100111);
    wire is_br   = (in[6:0] == 7'b1100011);
    wire [31:0] off_b = {{20{in[31]}}, in[7], in[30:25], in[11:8], 1'b0};
    wire [31:0] off_j = {{12{in[31]}}, in[19:12], in[20], in[30:21], 1'b0};
    wire guess = is_br & ctr[1];
    wire [31:0] next = pc + (is_jal ? off_j : guess ? off_b : 32'd4);
    wire go = imem_valid & ~wait_jalr & (~ib_valid | ib_take);
    assign imem_addr = pc;

    wire [BHT_AW-1:0] ti = tr_pc[BHT_AW+1:2];
    wire [1:0] old = bht[{ti, 1'b0} +: 2];
    always @(posedge clk) begin
        if (rst) begin
            pc <= RESET_PC; ib_valid <= 1'b0; wait_jalr <= 1'b0;
        end else if (redirect) begin
            pc <= redirect_pc; ib_valid <= 1'b0; wait_jalr <= 1'b0;
        end else begin
            if (go) begin
                pc <= {next[31:2], 2'b00};     // a misaligned target traps, never reaches fetch
                ib_valid <= 1'b1;
                wait_jalr <= is_jalr;
            end else if (ib_take) ib_valid <= 1'b0;
        end
        if (go) begin ib_pc <= pc; ib_instr <= in; ib_taken <= guess; end
        if (rst) bht <= {(1 << BHT_AW){2'b01}};
        else if (tr_valid & tr_taken  & (old != 2'b11)) bht[{ti, 1'b0} +: 2] <= old + 2'b01;
        else if (tr_valid & ~tr_taken & (old != 2'b00)) bht[{ti, 1'b0} +: 2] <= old - 2'b01;
    end
endmodule
