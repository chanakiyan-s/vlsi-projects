// Machine-mode CSRs needed for precise traps, plus the performance counters.
// CSR instructions run alone (empty reorder buffer), so no renaming is needed here.
module csr_file (
    input  wire        clk,
    input  wire        rst,
    // access by a CSR instruction
    input  wire [11:0] addr,
    input  wire [2:0]  f3,
    input  wire [4:0]  rs1,        // register number, or the 5-bit immediate
    input  wire [31:0] rs1_val,
    input  wire        go,
    output reg  [31:0] rdata,
    output wire        legal,
    // trap at commit
    input  wire        trap,
    input  wire [31:0] trap_pc,
    input  wire [3:0]  trap_cause,
    input  wire [31:0] trap_val,
    input  wire        retire,
    output reg  [31:0] mtvec,
    output reg  [31:0] mepc
);
    parameter TRAP_VECTOR = 32'h0000_0010;
    reg [31:0] mscratch, mtval;
    reg [3:0]  mcause;
    reg [63:0] cycle, instret;
    reg known;
    always @(*) begin
        known = 1'b1;
        case (addr)
            12'h305: rdata = mtvec;
            12'h340: rdata = mscratch;
            12'h341: rdata = mepc;
            12'h342: rdata = {28'd0, mcause};
            12'h343: rdata = mtval;
            12'hC00, 12'hB00: rdata = cycle[31:0];
            12'hC80, 12'hB80: rdata = cycle[63:32];
            12'hC02, 12'hB02: rdata = instret[31:0];
            12'hC82, 12'hB82: rdata = instret[63:32];
            12'hF14: rdata = 32'd0;                     // mhartid
            default: begin rdata = 32'd0; known = 1'b0; end
        endcase
    end
    // CSRRS/CSRRC with x0 only read. Addresses 0xC00 and above are read-only.
    wire wants_write = (f3[1:0] == 2'b01) | (rs1 != 5'd0);
    assign legal = known & ~(wants_write & (addr[11:10] == 2'b11));
    wire [31:0] src = f3[2] ? {27'd0, rs1} : rs1_val;
    wire [31:0] nxt = (f3[1:0] == 2'b01) ? src : (f3[1:0] == 2'b10) ? (rdata | src) : (rdata & ~src);
    wire we = go & legal & wants_write;

    always @(posedge clk) begin
        if (rst) begin
            mtvec <= TRAP_VECTOR; mepc <= 32'd0; mscratch <= 32'd0; mtval <= 32'd0;
            mcause <= 4'd0; cycle <= 64'd0; instret <= 64'd0;
        end else begin
            cycle <= cycle + 64'd1;
            if (retire) instret <= instret + 64'd1;
            if (trap) begin
                mepc <= trap_pc; mcause <= trap_cause; mtval <= trap_val;
            end else if (we) begin
                case (addr)
                    12'h305: mtvec    <= {nxt[31:2], 2'b00};    // direct mode only
                    12'h340: mscratch <= nxt;
                    12'h341: mepc     <= {nxt[31:2], 2'b00};
                    12'h342: mcause   <= nxt[3:0];
                    12'h343: mtval    <= nxt;
                    default: ;                                  // counters ignore writes
                endcase
            end
        end
    end
endmodule
