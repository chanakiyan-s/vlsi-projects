`timescale 1ns/1ps
// UART transmitter: 8 data bits, optional even/odd parity, 1 or 2 stop bits, LSB first
module uart_tx (
    input  wire       clk,
    input  wire       rst_n,
    input  wire       tick16,
    input  wire       parity_en,    // 1 = add parity bit
    input  wire       parity_odd,   // 1 = odd parity, 0 = even
    input  wire       two_stop,     // 1 = 2 stop bits
    input  wire [7:0] data,
    input  wire       valid,        // request (held until ready)
    output wire       ready,
    output reg        txd
);
    localparam IDLE = 3'd0, START = 3'd1, DATA = 3'd2, PAR = 3'd3, STOP1 = 3'd4, STOP2 = 3'd5;
    reg [2:0] state;
    reg [3:0] os;        // oversample counter (16 ticks per bit)
    reg [2:0] bitn;
    reg [7:0] sh;
    reg       par;

    assign ready = (state == IDLE);
    wire bit_end = tick16 && (os == 4'd15);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state <= IDLE; os <= 0; bitn <= 0; sh <= 0; txd <= 1'b1; par <= 0;
        end else begin
            if (tick16 && state != IDLE) os <= os + 1'b1;
            case (state)
                IDLE: begin
                    txd <= 1'b1;
                    if (valid) begin
                        sh <= data; par <= ^data ^ parity_odd;
                        os <= 0; state <= START; txd <= 1'b0;
                    end
                end
                START: if (bit_end) begin state <= DATA; bitn <= 0; txd <= sh[0]; end
                DATA:  if (bit_end) begin
                    sh <= {1'b0, sh[7:1]};
                    if (bitn == 3'd7) begin
                        if (parity_en) begin state <= PAR; txd <= par; end
                        else           begin state <= STOP1; txd <= 1'b1; end
                    end else begin
                        bitn <= bitn + 1'b1; txd <= sh[1];
                    end
                end
                PAR:   if (bit_end) begin state <= STOP1; txd <= 1'b1; end
                STOP1: if (bit_end) state <= two_stop ? STOP2 : IDLE;
                STOP2: if (bit_end) state <= IDLE;
                default: state <= IDLE;
            endcase
        end
    end
endmodule
