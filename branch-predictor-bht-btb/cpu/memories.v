`timescale 1ns/1ps
// -----------------------------------------------------------------------------
// Instruction ROM (word addressed, loaded from hex file) - combinational read
// -----------------------------------------------------------------------------
module imem #(parameter WORDS = 1024, parameter INIT = "program.hex") (
    input  wire [31:0] addr,
    output wire [31:0] instr
);
    reg [31:0] mem [0:WORDS-1];
    integer k;
    initial begin
        for (k = 0; k < WORDS; k = k + 1) mem[k] = 32'h00000013; // NOP
        $readmemh(INIT, mem);
    end
    assign instr = mem[addr[$clog2(WORDS)+1:2]];
endmodule

// -----------------------------------------------------------------------------
// Data RAM: byte-enable write (synchronous), combinational read
// Supports LB/LH/LW/LBU/LHU and SB/SH/SW (naturally aligned)
// -----------------------------------------------------------------------------
module dmem #(parameter WORDS = 1024) (
    input  wire        clk,
    input  wire        we,
    input  wire [2:0]  funct3,
    input  wire [31:0] addr,
    input  wire [31:0] wdata,
    output reg  [31:0] rdata
);
    reg [31:0] mem [0:WORDS-1];
    integer k;
    initial for (k = 0; k < WORDS; k = k + 1) mem[k] = 32'b0;

    wire [$clog2(WORDS)-1:0] widx = addr[$clog2(WORDS)+1:2];
    wire [1:0]  bo   = addr[1:0];
    wire [31:0] word = mem[widx];

    // store
    always @(posedge clk) if (we) begin
        case (funct3[1:0])
            2'b00: case (bo)
                       2'd0: mem[widx][7:0]   <= wdata[7:0];
                       2'd1: mem[widx][15:8]  <= wdata[7:0];
                       2'd2: mem[widx][23:16] <= wdata[7:0];
                       2'd3: mem[widx][31:24] <= wdata[7:0];
                   endcase
            2'b01: if (bo[1]) mem[widx][31:16] <= wdata[15:0];
                   else       mem[widx][15:0]  <= wdata[15:0];
            default: mem[widx] <= wdata;
        endcase
    end

    // load + sign/zero extension
    wire [31:0] word_sh = word >> {bo, 3'b000};
    wire [7:0]  byte_v  = word_sh[7:0];
    wire [15:0] half_v = bo[1] ? word[31:16] : word[15:0];
    always @(*) begin
        case (funct3)
            3'b000: rdata = {{24{byte_v[7]}},  byte_v};  // LB
            3'b001: rdata = {{16{half_v[15]}}, half_v};  // LH
            3'b100: rdata = {24'b0, byte_v};             // LBU
            3'b101: rdata = {16'b0, half_v};             // LHU
            default:rdata = word;                        // LW
        endcase
    end
endmodule
