// Power-gating controller for the multiplier (always-on domain).
//   sleep: isolate the outputs, then open the power switch
//   wake : close the switch, wait until the supply is good, then un-isolate
// iso and pwr_en are state bits, so they come straight from flops. A glitch on
// a power switch or an isolation enable would be a real failure.
module mul_pwr_ctrl #(
    parameter IDLE = 16             // idle cycles before going to sleep
) (
    input  wire clk, rst_n,
    input  wire sleep_en,           // 0 = keep the multiplier powered
    input  wire req,                // a multiply is waiting at the input
    input  wire busy,               // a multiply is inside the island
    input  wire pwr_ack,            // supply good, from the switch, asynchronous
    output wire pwr_en,             // 1 = switch closed
    output wire iso,                // 1 = clamp the island's outputs
    output wire ready               // island usable in this cycle
);
    localparam CW = $clog2(IDLE + 1);
    /* verilator lint_off WIDTHTRUNC */
    localparam [CW-1:0] LAST = IDLE - 1;
    /* verilator lint_on WIDTHTRUNC */
    //                      {id, iso, pwr_en}
    localparam [2:0] ON   = 3'b0_0_1,
                     ISOL = 3'b0_1_1,
                     OFF  = 3'b0_1_0,
                     WAKE = 3'b1_1_1;
    reg [2:0]    state;
    reg [CW-1:0] cnt;
    reg [1:0]    ack_s;
    wire         need = req | busy | ~sleep_en;
    wire         ack  = ack_s[1];

    // Reset value 1 = "not yet known to be off", so a reset in the middle of
    // operation still waits for the old supply to be reported gone.
    always @(posedge clk or negedge rst_n)
        if (!rst_n) ack_s <= 2'b11;
        else        ack_s <= {ack_s[0], pwr_ack};

    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin
            state <= OFF;
            cnt   <= {CW{1'b0}};
        end else begin
            case (state)
                ON:
                    if (need)             cnt <= {CW{1'b0}};
                    else if (cnt == LAST) begin cnt <= {CW{1'b0}}; state <= ISOL; end
                    else                  cnt <= cnt + 1'b1;
                ISOL:    state <= need ? ON : OFF;      // supply still up: may turn back
                OFF:     if (!ack && need) state <= WAKE;   // !ack: old supply is gone
                WAKE:    if (ack) state <= ON;
                default: state <= OFF;
            endcase
        end

    assign pwr_en = state[0];
    assign iso    = state[1];
    assign ready  = (state == ON);
endmodule
