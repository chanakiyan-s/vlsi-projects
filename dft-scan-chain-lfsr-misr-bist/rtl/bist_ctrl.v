// Logic BIST sequencer.
//
//   IDLE -> INIT -> SHIFT (LEN clocks) -> CAPTURE (1 clock) -> SHIFT ... -> CHECK -> CLEAN -> IDLE
//
// While one response shifts out, the next pattern shifts in, so npat patterns
// need npat + 1 shift phases and npat captures.
module bist_ctrl #(
    parameter LEN = 14
) (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        start,        // ignored while busy
    input  wire [15:0] npat,         // number of patterns, sampled at start
    input  wire        sig_match,
    output wire        init,         // seed the LFSR, clear the MISR
    output wire        shift,        // scan enable, LFSR enable
    output wire        compact,      // MISR enable
    output reg         busy,
    output reg         done,         // stays high until the next start
    output reg         pass,
    output reg         core_rst_n    // straight from a flip-flop, so no glitches
);
    localparam [2:0] IDLE = 3'd0, INIT = 3'd1, SHIFT = 3'd2,
                     CAPTURE = 3'd3, CHECK = 3'd4, CLEAN = 3'd5;
    localparam [7:0] LAST = LEN - 1;

    reg [2:0]  state;
    reg [7:0]  bitcnt;
    reg [15:0] left;       // captures still to do
    reg        first;      // the first unload is the old, unknown core state

    assign init    = (state == INIT);
    assign shift   = (state == SHIFT);
    assign compact = (state == SHIFT) & ~first;

    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin
            state      <= IDLE;
            bitcnt     <= 8'd0;
            left       <= 16'd0;
            first      <= 1'b1;
            busy       <= 1'b0;
            done       <= 1'b0;
            pass       <= 1'b0;
            core_rst_n <= 1'b1;
        end else begin
            core_rst_n <= 1'b1;
            case (state)
                IDLE: if (start) begin
                    state <= INIT;
                    left  <= npat;
                    busy  <= 1'b1;
                    done  <= 1'b0;
                    pass  <= 1'b0;
                end
                INIT: begin
                    state  <= SHIFT;
                    bitcnt <= 8'd0;
                    first  <= 1'b1;
                end
                SHIFT: begin
                    bitcnt <= bitcnt + 8'd1;
                    if (bitcnt == LAST)
                        state <= (left == 16'd0) ? CHECK : CAPTURE;
                end
                CAPTURE: begin
                    state  <= SHIFT;
                    bitcnt <= 8'd0;
                    first  <= 1'b0;
                    left   <= left - 16'd1;
                end
                CHECK: begin
                    pass       <= sig_match;
                    core_rst_n <= 1'b0;      // the core holds random data: clean it
                    state      <= CLEAN;
                end
                default: begin               // CLEAN
                    state <= IDLE;
                    busy  <= 1'b0;
                    done  <= 1'b1;
                end
            endcase
        end
endmodule
