`timescale 1ns/1ps
// =============================================================================
// Glitch-free mux for N unrelated clocks, with a control state machine
// -----------------------------------------------------------------------------
//  * sel may change at any time, even in the middle of a switch. A change that
//    arrives during a switch is handled when that switch is over.
//  * sel >= N switches the output off (low).
//  * A stopped clock cannot block the mux: after TIMEOUT control clocks the
//    channel is cleared asynchronously.
//
// One switch:  request off -> wait for "off" -> clear the old channel ->
//              release the new channel -> request on -> wait for "on"
// Safety argument: at most one ch_rst_n bit is ever high, and a channel in reset
// has its enable at 0, so two clocks can never drive the output together.
//
// TIMEOUT must be longer than about 5 periods of the slowest clock. If it is too
// short, a slow but healthy clock is cut off in the middle of a pulse.
// =============================================================================
module clkmux_safe #(
    parameter N       = 4,
    parameter SW      = 2,              // width of sel
    parameter TIMEOUT = 255             // in cclk cycles, 8 or more
)(
    input  wire          cclk,          // control clock, must always run
    input  wire          rst_n,         // release must be synchronous to cclk
    input  wire [SW-1:0] sel,           // synchronous to cclk
    input  wire [N-1:0]  clk_i,
    output wire          clk_o,
    output reg  [SW-1:0] active,        // the selected input, valid with ready
    output wire          ready,         // clk_o follows clk_i[active]
    output reg           forced_off,    // the last clock left had stopped
    output reg           no_clock       // the wanted clock does not run
);
    localparam [2:0] OFF = 0, ARM = 1, WAIT_ON = 2, ON = 3, WAIT_OFF = 4, FLUSH = 5, FAIL = 6;
    localparam TW = $clog2(TIMEOUT + 1);
    localparam integer TL = TIMEOUT - 1;

    reg  [2:0]    st;
    reg  [TW-1:0] tmr;
    reg  [N-1:0]  req;                  // one bit per channel, flop outputs only
    reg  [N-1:0]  ch_rst_n;             // at most one bit is high
    wire [N-1:0]  en;                   // gate enables, each in its clock's domain
    wire [N-1:0]  ack;                  // en, seen from cclk

    wire          sel_ok = ({1'b0, sel} < N[SW:0]);
    reg           my_ack;
    integer       k;
    always @(*) begin
        my_ack = 1'b0;
        for (k = 0; k < N; k = k + 1) if (active == k[SW-1:0]) my_ack = ack[k];
    end
    wire          expired = (tmr == TL[TW-1:0]);
    wire [N-1:0]  one     = {{(N-1){1'b0}}, 1'b1};

    assign ready = (st == ON);

    always @(posedge cclk or negedge rst_n)
        if (!rst_n) begin
            st <= OFF; tmr <= 0; req <= 0; ch_rst_n <= 0;
            active <= 0; forced_off <= 1'b0; no_clock <= 1'b0;
        end else begin
            tmr <= tmr + 1'b1;
            case (st)
                OFF: if (sel_ok) begin
                    active   <= sel;
                    ch_rst_n <= one << sel;         // req is still 0 here, so the
                    st       <= ARM;                // reset release cannot matter
                end
                ARM: begin
                    req <= one << active;
                    tmr <= 0;
                    st  <= WAIT_ON;
                end
                WAIT_ON: if (my_ack) begin
                    st <= ON; no_clock <= 1'b0;
                end else if (expired) begin
                    st <= FLUSH; tmr <= 0; no_clock <= 1'b1;
                    req <= 0; ch_rst_n <= 0;
                end
                ON: if (sel != active) begin
                    st <= WAIT_OFF; tmr <= 0; req <= 0;
                end
                WAIT_OFF: if (!my_ack || expired) begin
                    st <= FLUSH; tmr <= 0;
                    forced_off <= my_ack;
                    ch_rst_n   <= 0;
                end
                FLUSH: if (tmr == 3)                // an old "on" may still be inside
                    st <= no_clock ? FAIL : OFF;    // the ack synchroniser
                default: if (sel != active) begin   // FAIL: wait for another choice
                    st <= OFF; no_clock <= 1'b0;
                end
            endcase
        end

    // --------------------------------------------------------- one per clock
    wire [N-1:0] g;
    genvar i;
    generate for (i = 0; i < N; i = i + 1) begin : ch
        clkmux_ch u_ch  (.clk(clk_i[i]), .rst_n(ch_rst_n[i]), .req(req[i]), .en(en[i]), .gclk(g[i]));
        sync_2ff  u_ack (.clk(cclk), .rst_n(rst_n), .d(en[i]), .q(ack[i]));
    end endgenerate
    clk_or #(.N(N)) u_or (.a(g), .y(clk_o));
endmodule
