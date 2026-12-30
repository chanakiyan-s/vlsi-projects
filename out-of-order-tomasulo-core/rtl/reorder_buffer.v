// Reorder buffer (ROB): a circular queue in program order. Instructions enter at the tail,
// finish in any order and leave at the head. The entry number is the tag used everywhere.
module reorder_buffer #(parameter TW = 4) (
    input  wire          clk,
    input  wire          rst,
    // dispatch
    input  wire          al_valid,
    output wire [TW-1:0] al_tag,
    output wire          full,
    output wire          empty,
    input  wire [31:0]   al_pc,
    input  wire [4:0]    al_rd,
    input  wire          al_wr,
    input  wire          al_done,
    input  wire          al_exc,
    input  wire [3:0]    al_cause,
    input  wire [31:0]   al_value,
    input  wire          al_load,
    input  wire          al_store,
    input  wire          al_branch,
    // common data bus
    input  wire          cdb_valid,
    input  wire [TW-1:0] cdb_tag,
    input  wire [31:0]   cdb_data,
    input  wire          cdb_exc,
    input  wire [3:0]    cdb_cause,
    // branch outcome (no register value, so not on the bus)
    input  wire          br_valid,
    input  wire [TW-1:0] br_tag,
    input  wire          br_taken,
    input  wire          br_exc,
    input  wire          br_late,       // mispredicted, recover at commit (CKPTS = 0)
    input  wire [31:0]   br_target,
    // store has its address and data
    input  wire          st_valid,
    input  wire [TW-1:0] st_tag,
    input  wire          st_exc,
    input  wire [31:0]   st_addr,
    // operand reads at dispatch
    input  wire [TW-1:0] r1_tag,
    output wire          r1_done,
    output wire [31:0]   r1_value,
    input  wire [TW-1:0] r2_tag,
    output wire          r2_done,
    output wire [31:0]   r2_value,
    // squash everything younger than kill_tag
    input  wire          kill,
    input  wire [TW-1:0] kill_tag,
    // commit
    output wire [TW-1:0] head_tag,
    output wire          store_req,     // the head is a store that is ready to write
    input  wire          store_ack,
    output wire          com_valid,
    output wire          com_we,
    output wire          com_mem,
    output wire          com_branch,
    output wire          com_taken,
    output wire          com_late,
    output wire          com_trap,
    output wire [31:0]   com_pc,
    output wire [4:0]    com_rd,
    output wire [31:0]   com_value,
    output wire [3:0]    com_cause
);
    localparam N = 1 << TW;
    reg [TW:0] head, tail;              // one extra bit tells full from empty
    reg [31:0] pc    [0:N-1];
    reg [31:0] value [0:N-1];           // result, mtval or late branch target
    reg [4:0]  rd    [0:N-1];
    reg [3:0]  cause [0:N-1];
    reg [N-1:0] done, exc, wr, load, store, branch, taken, late;

    wire [TW-1:0] h = head[TW-1:0];
    assign al_tag   = tail[TW-1:0];
    assign head_tag = h;
    assign empty    = (head == tail);
    assign full     = (al_tag == h) & ~empty;
    assign r1_done  = done[r1_tag];
    assign r1_value = value[r1_tag];
    assign r2_done  = done[r2_tag];
    assign r2_value = value[r2_tag];

    wire ready = ~empty & done[h];
    assign com_trap   = ready & exc[h];
    assign store_req  = ready & ~exc[h] & store[h];
    assign com_valid  = ready & ~exc[h] & (~store[h] | store_ack);
    assign com_we     = com_valid & wr[h];
    assign com_mem    = com_valid & (load[h] | store[h]);
    assign com_branch = com_valid & branch[h];
    assign com_taken  = taken[h];
    assign com_late   = com_valid & late[h];
    assign com_pc     = pc[h];
    assign com_rd     = rd[h];
    assign com_value  = value[h];
    assign com_cause  = cause[h];

    wire flush = com_trap | com_late;
    wire [TW-1:0] kill_age = kill_tag - h;
    wire [TW:0]   one = {{TW{1'b0}}, 1'b1};

    always @(posedge clk) begin
        if (rst) begin
            head <= {TW+1{1'b0}}; tail <= {TW+1{1'b0}};
        end else if (flush) begin
            head <= {TW+1{1'b0}}; tail <= {TW+1{1'b0}};
        end else begin
            if (com_valid) head <= head + one;
            if (kill) tail <= head + {1'b0, kill_age} + one;   // keep up to the branch itself
            else if (al_valid) tail <= tail + one;
        end
        if (al_valid) begin
            pc[al_tag] <= al_pc;     rd[al_tag] <= al_rd;       value[al_tag] <= al_value;
            cause[al_tag] <= al_cause;
            done[al_tag] <= al_done; exc[al_tag] <= al_exc;     wr[al_tag] <= al_wr;
            load[al_tag] <= al_load; store[al_tag] <= al_store; branch[al_tag] <= al_branch;
            taken[al_tag] <= 1'b0;   late[al_tag] <= 1'b0;
        end
        if (cdb_valid) begin
            done[cdb_tag] <= 1'b1; value[cdb_tag] <= cdb_data;
            exc[cdb_tag] <= cdb_exc; cause[cdb_tag] <= cdb_cause;
        end
        if (br_valid) begin
            done[br_tag] <= 1'b1; value[br_tag] <= br_target; taken[br_tag] <= br_taken;
            exc[br_tag] <= br_exc; cause[br_tag] <= 4'd0; late[br_tag] <= br_late;
        end
        if (st_valid) begin
            done[st_tag] <= 1'b1; value[st_tag] <= st_addr;
            exc[st_tag] <= st_exc; cause[st_tag] <= 4'd6;
        end
    end
endmodule
