`timescale 1ns/1ps
// Integer divider with RISC-V rules, one subtraction step (or two bits) per clock.
//   ARCH = 0 : radix-2 restoring
//   ARCH = 1 : radix-2 non-restoring, no path from the adder's sign to its own result
//   ARCH = 2 : radix-4, 2 quotient bits per clock, three subtractions side by side
//   SKIP = 1 : count leading zeros first and leave out all steps whose quotient bit
//              is known to be 0
//
// Works on absolute values and repairs the signs at the end:
//   start  |n|, |d|; division by zero is answered at once
//   NORM   (SKIP or ARCH 2) skip distance, 3 x d
//   RUN    the steps
//   CORR   (ARCH 1) add d back if the remainder ended negative
//   FIX    signs
// {r, q} is one long shift register. q starts as |n|: its bits move into r at the top while
// quotient bits enter at the bottom.
module div_core #(parameter XLEN = 32, parameter ARCH = 0, parameter SKIP = 1) (
    input  wire            clk,
    input  wire            rst_n,
    input  wire            start,
    input  wire            kill,
    input  wire            is_signed,
    input  wire [XLEN-1:0] n,         // dividend
    input  wire [XLEN-1:0] dv,        // divisor
    output wire            busy,
    output wire            done,      // the result is ready after this clock edge
    output wire [XLEN-1:0] quo,
    output wire [XLEN-1:0] rem
);
    localparam [2:0] IDLE = 3'd0, NORM = 3'd1, RUN = 3'd2, CORR = 3'd3, FIX = 3'd4;
    localparam CW    = $clog2(XLEN + 1);
    localparam BITS  = (ARCH == 2) ? 2 : 1;                 // quotient bits per step
    localparam STEPS = XLEN / BITS;
    localparam [2:0] AFTER_START = (SKIP != 0 || ARCH == 2) ? NORM : RUN;
    localparam [2:0] AFTER_RUN   = (ARCH == 1) ? CORR : FIX;

    reg [2:0]      st;
    reg [CW-1:0]   cnt;                                     // steps left
    reg [XLEN-1:0] q, d;
    reg [XLEN:0]   r;                                       // bit XLEN: sign (ARCH 1)
    reg            neg_q, neg_r;

    wire n_neg = is_signed & n[XLEN-1];
    wire d_neg = is_signed & dv[XLEN-1];
    wire zero  = (dv == {XLEN{1'b0}});

    assign busy = (st != IDLE);
    assign done = ~kill & ((start & zero) | (st == FIX));
    assign quo  = q;
    assign rem  = r[XLEN-1:0];

    // ------------------------------------------------------------------ skipping
    wire [CW-1:0]   n_steps;                                // steps that remain
    wire [2*XLEN:0] n_rq;                                   // {r, q} after the skip
    generate if (SKIP != 0) begin : g_skip
        // quotient bits needed: lz(d) - lz(n) + 1, or none if n is shorter than d
        wire [CW-1:0] lzn, lzd;
        lzc #(.W(XLEN)) u_lzn (.d(q), .n(lzn));
        lzc #(.W(XLEN)) u_lzd (.d(d), .n(lzd));
        wire          none = (lzn > lzd);
        wire [CW-1:0] bits = none ? {CW{1'b0}} : lzd - lzn + 1'b1;
        wire [CW-1:0] nb   = (ARCH == 2) ? {bits[CW-1:1] + {{CW-2{1'b0}}, bits[0]}, 1'b0} : bits;
        assign n_steps = (ARCH == 2) ? nb >> 1 : nb;
        assign n_rq    = {{XLEN+1{1'b0}}, q} << (XLEN[CW-1:0] - nb);
    end else begin : g_noskip
        assign n_steps = STEPS[CW-1:0];
        assign n_rq    = {{XLEN+1{1'b0}}, q};
    end endgenerate

    // ------------------------------------------------------------------ one step
    wire [XLEN:0]   s_r;                                    // next remainder
    wire [BITS-1:0] s_q;                                    // new quotient bits
    generate if (ARCH == 0) begin : g_rest
        // try to subtract; keep the old value if the result is negative
        wire [XLEN:0] t    = {r[XLEN-1:0], q[XLEN-1]};
        wire [XLEN:0] diff = t - {1'b0, d};
        assign s_q = ~diff[XLEN];
        assign s_r = diff[XLEN] ? t : diff;
    end else if (ARCH == 1) begin : g_nonrest
        // subtract if the remainder is positive, add if it is negative
        wire [XLEN:0] t = {r[XLEN-1:0], q[XLEN-1]};
        assign s_r = t + ({1'b0, d} ^ {XLEN+1{~r[XLEN]}}) + {{XLEN{1'b0}}, ~r[XLEN]};
        assign s_q = ~s_r[XLEN];
    end else begin : g_radix4
        reg  [XLEN+1:0] d3;                                 // 3 x d, made in NORM
        wire [XLEN+2:0] t  = {1'b0, r[XLEN-1:0], q[XLEN-1:XLEN-2]};
        wire [XLEN+2:0] t1 = t - {3'b0, d};
        wire [XLEN+2:0] t2 = t - {2'b0, d, 1'b0};
        wire [XLEN+2:0] t3 = t - {1'b0, d3};
        always @(posedge clk or negedge rst_n)
            if (!rst_n)          d3 <= {XLEN+2{1'b0}};
            else if (st == NORM) d3 <= {2'b0, d} + {1'b0, d, 1'b0};
        assign s_q = !t3[XLEN+2] ? 2'd3 : !t2[XLEN+2] ? 2'd2 : !t1[XLEN+2] ? 2'd1 : 2'd0;
        assign s_r = !t3[XLEN+2] ? t3[XLEN:0] : !t2[XLEN+2] ? t2[XLEN:0]
                   : !t1[XLEN+2] ? t1[XLEN:0] : t[XLEN:0];
    end endgenerate

    // ------------------------------------------------------------------ control
    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin
            st <= IDLE; cnt <= {CW{1'b0}}; q <= {XLEN{1'b0}}; d <= {XLEN{1'b0}};
            r <= {XLEN+1{1'b0}}; neg_q <= 1'b0; neg_r <= 1'b0;
        end else if (kill) st <= IDLE;
        else if (start) begin
            d     <= d_neg ? -dv : dv;
            cnt   <= STEPS[CW-1:0];
            neg_q <= n_neg ^ d_neg;
            neg_r <= n_neg;
            if (zero) begin                                 // RISC-V: no trap, fixed answer
                q <= {XLEN{1'b1}}; r <= {1'b0, n}; st <= IDLE;
            end else begin
                q <= n_neg ? -n : n; r <= {XLEN+1{1'b0}}; st <= AFTER_START;
            end
        end else case (st)
            NORM: begin
                {r, q} <= n_rq; cnt <= n_steps;
                st <= (n_steps == {CW{1'b0}}) ? FIX : RUN;
            end
            RUN: begin
                r <= s_r; q <= {q[XLEN-1-BITS:0], s_q}; cnt <= cnt - 1'b1;
                if (cnt == {{CW-1{1'b0}}, 1'b1}) st <= AFTER_RUN;
            end
            CORR: begin
                if (r[XLEN]) r <= r + {1'b0, d};
                st <= FIX;
            end
            FIX: begin
                if (neg_q) q <= -q;
                if (neg_r) r <= {1'b0, -r[XLEN-1:0]};
                st <= IDLE;
            end
            default: st <= IDLE;
        endcase
endmodule
