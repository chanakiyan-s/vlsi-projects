`timescale 1ns/1ps
// RISC-V M extension: multiply and divide unit (RV32M, and RV64M with WORD = 1).
//
//   MUL_ARCH : 0 = radix-2 shift and add, 1 = radix-4 Booth, 2 = one-clock multiplier
//   DIV_ARCH : 0 = restoring, 1 = non-restoring, 2 = radix-4
//   SKIP     : 1 = the divider skips leading zeros, so its time depends on the operands
//   FUSE     : 1 = MULH + MUL or DIV + REM on the same operands calculate only once
//   WORD     : 1 = the RV64 "W" instructions, which use the lower half of the registers
//
// One operation at a time. valid/ready on both sides. flush drops the operation in
// flight, for a processor that finds out that the instruction should not run.
module muldiv_unit #(
    parameter XLEN     = 32,         // even, at least 4
    parameter MUL_ARCH = 1,
    parameter DIV_ARCH = 0,
    parameter SKIP     = 1,
    parameter FUSE     = 1,
    parameter WORD     = (XLEN == 64) ? 1 : 0,
    parameter TAG_W    = 5           // travels with the operation, e.g. the rd number
) (
    input  wire             clk,
    input  wire             rst_n,
    input  wire             flush,
    // request
    input  wire             req_valid,
    output wire             req_ready,
    input  wire [2:0]       req_op,  // funct3 of the instruction
    input  wire             req_word,
    input  wire [XLEN-1:0]  req_a,   // rs1
    input  wire [XLEN-1:0]  req_b,   // rs2
    input  wire [TAG_W-1:0] req_tag,
    // response
    output wire             resp_valid,
    input  wire             resp_ready,
    output wire [XLEN-1:0]  resp_data,
    output wire [TAG_W-1:0] resp_tag
);
    localparam H = XLEN / 2;
    localparam [1:0] IDLE = 2'd0, MUL = 2'd1, DIV = 2'd2, RESP = 2'd3;

    reg [1:0]       st;
    reg             start;                     // first clock of MUL or DIV
    reg [2:0]       op_q;
    reg             word_q;
    reg [XLEN-1:0]  a_q, b_q;
    reg [TAG_W-1:0] tag_q;
    // The working registers of the two cores keep their last result. These flags say
    // whether it still belongs to the operands in a_q and b_q, and in which mode.
    reg             have_mul, have_div;
    reg [1:0]       mul_mode;                  // {a signed, b signed}
    reg [1:0]       div_mode;                  // {signed, word}

    assign resp_valid = (st == RESP);
    assign req_ready  = ~flush & ((st == IDLE) | (resp_valid & resp_ready));
    wire   accept     = req_valid & req_ready;

    // ------------------------------------------------------------------ decode
    // funct3: 0 MUL, 1 MULH, 2 MULHSU, 3 MULHU, 4 DIV, 5 DIVU, 6 REM, 7 REMU
    wire       r_word = (WORD != 0) & req_word & (req_op[2] | (req_op[1:0] == 2'b00));
    wire [1:0] r_mm   = {req_op[1:0] != 2'b11, ~req_op[1]};
    wire [1:0] r_dm   = {~req_op[0], r_word};
    wire       same   = (req_a == a_q) & (req_b == b_q);
    // the lower half of a product is the same for signed and unsigned operands
    wire       hit_m  = same & have_mul & ((req_op[1:0] == 2'b00) | (r_mm == mul_mode));
    wire       hit_d  = same & have_div & (r_dm == div_mode);
    wire       hit    = (FUSE != 0) & (req_op[2] ? hit_d : hit_m);

    // ------------------------------------------------------------------ the two cores
    wire            m_done, m_busy, d_done, d_busy;
    wire [XLEN-1:0] m_hi, m_lo, d_q, d_r;
    wire            m_start = start & (st == MUL);
    wire            d_start = start & (st == DIV);

    generate if (MUL_ARCH == 2) begin : g_mfast
        mul_fast #(.XLEN(XLEN)) u_mul (.clk(clk), .rst_n(rst_n), .start(m_start), .kill(flush),
            .a(a_q), .b(b_q), .a_signed(mul_mode[1]), .b_signed(mul_mode[0]),
            .busy(m_busy), .done(m_done), .hi(m_hi), .lo(m_lo));
    end else begin : g_mserial
        mul_serial #(.XLEN(XLEN), .BOOTH(MUL_ARCH)) u_mul (.clk(clk), .rst_n(rst_n),
            .start(m_start), .kill(flush), .a(a_q), .b(b_q),
            .a_signed(mul_mode[1]), .b_signed(mul_mode[0]),
            .busy(m_busy), .done(m_done), .hi(m_hi), .lo(m_lo));
    end endgenerate

    // DIVW and friends: extend the lower halves, then divide as usual
    wire            ds = div_mode[1], dw = div_mode[0];
    wire [XLEN-1:0] n  = dw ? {{XLEN-H{ds & a_q[H-1]}}, a_q[H-1:0]} : a_q;
    wire [XLEN-1:0] dv = dw ? {{XLEN-H{ds & b_q[H-1]}}, b_q[H-1:0]} : b_q;
    div_core #(.XLEN(XLEN), .ARCH(DIV_ARCH), .SKIP(SKIP)) u_div (.clk(clk), .rst_n(rst_n),
        .start(d_start), .kill(flush), .is_signed(ds), .n(n), .dv(dv),
        .busy(d_busy), .done(d_done), .quo(d_q), .rem(d_r));

    // ------------------------------------------------------------------ control
    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin
            st <= IDLE; start <= 1'b0; op_q <= 3'd0; word_q <= 1'b0; tag_q <= {TAG_W{1'b0}};
            a_q <= {XLEN{1'b0}}; b_q <= {XLEN{1'b0}};
            have_mul <= 1'b0; have_div <= 1'b0; mul_mode <= 2'b00; div_mode <= 2'b00;
        end else begin
            start <= 1'b0;
            if (flush) st <= IDLE;
            else if (accept) begin
                op_q <= req_op; word_q <= r_word; tag_q <= req_tag;
                a_q  <= req_a;  b_q <= req_b;
                st   <= hit ? RESP : req_op[2] ? DIV : MUL;
                start <= ~hit;
                if (!same) begin have_mul <= 1'b0; have_div <= 1'b0; end
                if (!hit &&  req_op[2]) begin have_div <= 1'b0; div_mode <= r_dm; end
                if (!hit && !req_op[2]) begin have_mul <= 1'b0; mul_mode <= r_mm; end
            end
            else if (m_done) begin st <= RESP; have_mul <= 1'b1; end
            else if (d_done) begin st <= RESP; have_div <= 1'b1; end
            else if (resp_valid & resp_ready) st <= IDLE;
        end

    // ------------------------------------------------------------------ result
    wire [XLEN-1:0] res = op_q[2] ? (op_q[1] ? d_r : d_q)
                                  : (op_q[1:0] == 2'b00) ? m_lo : m_hi;
    assign resp_data = word_q ? {{XLEN-H{res[H-1]}}, res[H-1:0]} : res;
    assign resp_tag  = tag_q;

`ifdef FORMAL
`include "fv_muldiv.vh"
`endif
endmodule
