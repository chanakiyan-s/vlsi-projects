`timescale 1ns/1ps
// UART receiver with 16x oversampling.
//  * 2-flop synchroniser on rxd (metastability protection, async input)
//  * start-bit validation at mid-bit (rejects glitches shorter than 1/2 bit)
//  * majority vote of samples 7,8,9 of each bit (noise immunity)
//  * parity error + framing error (bad stop bit) detection
module uart_rx (
    input  wire       clk,
    input  wire       rst_n,
    input  wire       tick16,
    input  wire       parity_en,
    input  wire       parity_odd,
    input  wire       rxd,
    output reg  [7:0] data,
    output reg        valid,        // 1-cycle pulse
    output reg        parity_err,
    output reg        frame_err
);
    // ---------------- synchroniser ----------------
    reg [1:0] sync;
    always @(posedge clk or negedge rst_n)
        if (!rst_n) sync <= 2'b11; else sync <= {sync[0], rxd};
    wire rx = sync[1];

    localparam IDLE = 3'd0, START = 3'd1, DATA = 3'd2, PAR = 3'd3, STOP = 3'd4;
    reg [2:0] state;
    reg [3:0] os;
    reg [2:0] bitn;
    reg [7:0] sh;
    reg [2:0] votes;
    reg       par_bit;

    wire maj = (votes[0] & votes[1]) | (votes[1] & votes[2]) | (votes[0] & votes[2]);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state <= IDLE; os <= 0; bitn <= 0; sh <= 0; votes <= 0; par_bit <= 0;
            data <= 0; valid <= 0; parity_err <= 0; frame_err <= 0;
        end else begin
            valid <= 1'b0;
            if (tick16) begin
                case (state)
                    IDLE: if (!rx) begin state <= START; os <= 0; end
                    START: begin
                        os <= os + 1'b1;
                        if (os == 4'd7) begin
                            if (rx) state <= IDLE;           // false start (glitch)
                        end else if (os == 4'd15) begin
                            state <= DATA; bitn <= 0;
                        end
                    end
                    DATA, PAR, STOP: begin
                        os <= os + 1'b1;
                        if (os == 4'd7 || os == 4'd8 || os == 4'd9)
                            votes <= {votes[1:0], rx};
                        if (os == 4'd10) begin
                            case (state)
                                DATA: begin
                                    sh <= {maj, sh[7:1]};
                                    if (bitn == 3'd7) state <= parity_en ? PAR : STOP;
                                    bitn <= bitn + 1'b1;
                                end
                                PAR:  begin par_bit <= maj; state <= STOP; end
                                STOP: begin
                                    data       <= sh;
                                    valid      <= 1'b1;
                                    frame_err  <= ~maj;
                                    parity_err <= parity_en & ((^sh ^ parity_odd) != par_bit);
                                    state      <= IDLE;   // resync on next falling edge
                                end
                                default: ;
                            endcase
                        end
                    end
                    default: state <= IDLE;
                endcase
            end
        end
    end
endmodule
