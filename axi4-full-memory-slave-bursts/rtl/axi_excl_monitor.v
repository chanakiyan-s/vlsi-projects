// Exclusive monitor: remembers which ID read which bytes exclusively, and forgets
// it as soon as anybody writes there.
//   arm      an exclusive read starts (before its first memory access)
//   wr_en    one beat is written to memory
//   chk_hit  1 if an exclusive write with these properties may go ahead now
//   consume  the exclusive write starts: its reservation is used up, hit or not
`timescale 1ns/1ps
module axi_excl_monitor #(
    parameter ID_W   = 4,
    parameter MEM_AW = 14,
    parameter SIZE_M = 3,            // log2 of the bus width in bytes
    parameter EX_N   = 2             // number of reservations, at least 1
)(
    input  wire              clk,
    input  wire              rst_n,
    input  wire              arm,
    input  wire [ID_W-1:0]   arm_id,
    input  wire [MEM_AW-1:0] arm_addr,
    input  wire [6:0]        arm_mask,
    input  wire [2:0]        arm_size,
    input  wire              wr_en,
    input  wire [MEM_AW-1:0] wr_addr,
    input  wire [ID_W-1:0]   chk_id,
    input  wire [MEM_AW-1:0] chk_addr,
    input  wire [6:0]        chk_mask,
    input  wire [2:0]        chk_size,
    input  wire              consume,
    output wire              chk_hit
);
    // A write beat is known by its bus word, so nothing smaller than one word is watched
    localparam [6:0] WORD = ~(7'h7F << SIZE_M);

    reg  [EX_N-1:0]   valid;
    reg  [ID_W-1:0]   id   [0:EX_N-1];
    reg  [MEM_AW-1:0] addr [0:EX_N-1];
    reg  [6:0]        mask [0:EX_N-1];   // same mask and size also means same length
    reg  [2:0]        size [0:EX_N-1];
    reg  [EX_N-1:0]   turn;              // one-hot: the slot to give up next if all are taken

    wire [EX_N-1:0] same_id, chk_same, touched, sel;
    wire [EX_N-1:0] free      = ~valid;
    wire [EX_N-1:0] free_1st  = free & (~free + 1'b1);     // lowest free slot
    wire            have_same = |same_id;

    assign sel = have_same ? same_id : (|free) ? free_1st : turn;

    genvar g;
    generate for (g = 0; g < EX_N; g = g + 1) begin : slot
        wire [MEM_AW-1:0] ignore = {{(MEM_AW-7){1'b0}}, mask[g] | WORD};
        assign same_id[g]  = valid[g] && (id[g] == arm_id);
        assign chk_same[g] = valid[g] && (id[g] == chk_id);
        assign touched[g]  = wr_en && (((addr[g] ^ wr_addr) & ~ignore) == 0);

        always @(posedge clk)
            if (!rst_n)                                      valid[g] <= 1'b0;
            else if (arm && sel[g])                          valid[g] <= 1'b1;
            else if (touched[g] || (consume && chk_same[g])) valid[g] <= 1'b0;

        always @(posedge clk)
            if (arm && sel[g]) begin
                id[g]   <= arm_id;
                addr[g] <= arm_addr;
                mask[g] <= arm_mask;
                size[g] <= arm_size;
            end
    end endgenerate

    // Give up slots in turn
    generate if (EX_N > 1) begin : g_rot
        always @(posedge clk)
            if (!rst_n)                        turn <= {{(EX_N-1){1'b0}}, 1'b1};
            else if (arm && !have_same && ~|free) turn <= {turn[EX_N-2:0], turn[EX_N-1]};
    end else begin : g_one
        always @(posedge clk) turn <= 1'b1;
    end endgenerate

    reg [EX_N-1:0] match;
    integer i;
    always @*
        for (i = 0; i < EX_N; i = i + 1)
            match[i] = chk_same[i] && (addr[i] == chk_addr) && (mask[i] == chk_mask) && (size[i] == chk_size);
    assign chk_hit = |match;

`ifdef FORMAL
    // The solver picks any ID and watches it. "seen" is true as long as that ID has read
    // exclusively and nobody has written to its bytes. The monitor may lose a reservation
    // (it has few places), but it must never say yes when "seen" is false.
    (* anyconst *) reg [ID_W-1:0] me;
    (* anyconst *) reg [6:0]      lane;              // any byte of the written bus word
    reg              past = 0, seen = 0, inv, once;
    reg [MEM_AW-1:0] s_addr;
    reg [6:0]        s_mask;
    reg [2:0]        s_size;
    wire [MEM_AW-1:0] s_wide = {{(MEM_AW-7){1'b0}}, s_mask};
    wire [MEM_AW-1:0] w_byte = (wr_addr & ~{{(MEM_AW-7){1'b0}}, WORD}) | {{(MEM_AW-7){1'b0}}, lane & WORD};
    wire inside = ((w_byte & ~s_wide) == (s_addr & ~s_wide));
    always @(posedge clk) begin
        past <= 1;
        if (!rst_n) seen <= 0;
        else if (arm && arm_id == me) begin
            seen <= 1; s_addr <= arm_addr; s_mask <= arm_mask; s_size <= arm_size;
        end else if ((wr_en && inside) || (consume && chk_id == me)) seen <= 0;
    end
    always @* if (!past) assume (!rst_n);
    integer a, b;
    always @* begin
        inv = 1; once = 1;
        for (a = 0; a < EX_N; a = a + 1) begin
            if (valid[a] && id[a] == me)
                inv = inv && seen && addr[a] == s_addr && mask[a] == s_mask && size[a] == s_size;
            for (b = 0; b < a; b = b + 1)
                if (valid[a] && valid[b] && id[a] == id[b]) once = 0;
        end
    end
    always @(posedge clk) if (past && rst_n) begin
        a_safe: assert (!(chk_hit && chk_id == me) ||
                        (seen && chk_addr == s_addr && chk_mask == s_mask && chk_size == s_size));
        a_inv:  assert (inv);                        // needed for the induction
        a_once: assert (once);                       // an ID has at most one place
        a_hot:  assert (turn != 0 && (turn & (turn - 1'b1)) == 0);
        c_hit:  cover (chk_hit && chk_id == me);
        c_lost: cover (seen && chk_id == me && chk_same == 0);      // thrown out by others
    end
`endif
endmodule
