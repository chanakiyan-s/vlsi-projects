// Runs one layer: Y = scale(X * W + bias), X is m rows of kb*N bytes, Y is m rows of pb*N bytes.
//   for p in 0..pb-1:  for k in 0..kb-1:   one tile = N x N weights, m activation rows
// Two small machines overlap: the loader fills the shadow weights of the next tile while the
// issuer sends the activation rows of the current one.
module sched #(
    parameter N = 8, parameter FAST = 1, parameter RW = 3,
    parameter UAW = 8, parameter WAW = 9, parameter QAW = 5, parameter MAW = 6, parameter BW = 6
) (
    input  wire           clk, rst_n,
    input  wire           start,            // one clock, settings are valid and stay constant
    input  wire [UAW-1:0] in_base,
    input  wire [WAW-1:0] wt_base,
    input  wire [QAW-1:0] q_base,
    input  wire [MAW-1:0] m_m1,             // m - 1
    input  wire [BW-1:0]  kb_m1,
    input  wire [2*BW-1:0] tiles,           // kb * pb
    // weight memory and tag for the array
    output reg            ld_act,
    output wire [WAW-1:0] ld_addr,
    output reg  [RW-1:0]  ld_row,
    // activation read and control word
    output reg            iss_act,
    output reg  [UAW-1:0] iss_addr,
    output wire           iss_swap, iss_first, iss_last,
    output reg  [MAW-1:0] iss_m,
    output reg  [QAW-1:0] iss_q
);
    localparam [RW-1:0] ROW_LAST = RW'(N - 1);
    localparam [RW-1:0] HOLD     = RW'(N - 2);

    reg [2*BW-1:0] ld_left, iss_left;       // tiles that were not started yet
    reg            sh_full;                 // shadow weights are waiting
    reg [RW-1:0]   hold;                    // FAST = 0: clocks until the shift chain may move
    reg [WAW-1:0]  ld_base;                 // first word of the current tile
    reg [BW-1:0]   k;

    // ---- issuer ----
    wire ld_end   = ld_act && (ld_row == ROW_LAST);
    wire iss_end  = (iss_m == m_m1);
    wire iss_go   = (sh_full || ld_end) && (!iss_act || iss_end) && (iss_left != 0);
    assign iss_swap  = iss_act && (iss_m == 0);
    assign iss_first = (k == 0);
    assign iss_last  = (k == kb_m1);

    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin
            iss_act  <= 1'b0;
            iss_left <= 0;
            sh_full  <= 1'b0;
        end else begin
            if (start)       iss_left <= tiles;
            else if (iss_go) iss_left <= iss_left - 1'b1;
            if (iss_go)       iss_act <= 1'b1;
            else if (iss_end) iss_act <= 1'b0;
            if (iss_go)       sh_full <= 1'b0;
            else if (ld_end)  sh_full <= 1'b1;
        end

    always @(posedge clk)
        if (start) begin
            iss_addr <= in_base;
            iss_q    <= q_base;
            iss_m    <= 0;
            k        <= 0;
        end else if (iss_act) begin
            iss_m    <= iss_end ? {MAW{1'b0}} : iss_m + 1'b1;
            iss_addr <= iss_addr + 1'b1;
            if (iss_end) begin
                k <= iss_last ? {BW{1'b0}} : k + 1'b1;
                if (iss_last) begin
                    iss_addr <= in_base;    // the next output block reads the same inputs again
                    iss_q    <= iss_q + 1'b1;
                end
            end
        end

    // ---- loader ----
    wire ld_go;
    generate
        if (FAST != 0) begin : g_fast
            assign ld_go   = (ld_left != 0) && ((!ld_act && !sh_full) || iss_go);
            assign ld_addr = ld_base + {{(WAW-RW){1'b0}}, ld_row};
        end else begin : g_shift
            assign ld_go   = (ld_left != 0) && !ld_act && !sh_full && (hold == 0);
            assign ld_addr = ld_base + {{(WAW-RW){1'b0}}, ROW_LAST - ld_row};   // bottom row first
        end
    endgenerate

    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin
            ld_act  <= 1'b0;
            ld_left <= 0;
            hold    <= 0;
        end else begin
            if (start)      ld_left <= tiles;
            else if (ld_go) ld_left <= ld_left - 1'b1;
            if (ld_go)       ld_act <= 1'b1;
            else if (ld_end) ld_act <= 1'b0;
            if (iss_go)         hold <= HOLD;
            else if (hold != 0) hold <= hold - 1'b1;
        end

    always @(posedge clk)
        if (start) begin
            ld_base <= wt_base;
            ld_row  <= 0;
        end else if (ld_act) begin
            ld_row <= ld_end ? {RW{1'b0}} : ld_row + 1'b1;
            if (ld_end) ld_base <= ld_base + N[WAW-1:0];
        end
endmodule
