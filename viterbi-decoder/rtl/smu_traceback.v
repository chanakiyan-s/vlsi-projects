// Survivor memory, traceback style. Decisions go into four RAM banks of D
// steps each. While bank n is being written:
//   bank n-1  is traced from its end to find where the best path entered it
//   bank n-2  waits
//   bank n-3  is decoded, starting from the state the last trace found
// So every decoded bit is found D to 2D steps behind the newest step, and
// each bank needs only one port. Decoding runs backwards, so a pair of D-bit
// buffers puts the bits in the right order again.
// Delay: the bit of step t is on out_bit after step t + 4D + 1.
module smu_traceback #(
    parameter K = 7,
    parameter D = 64
) (
    input  wire                clk,
    input  wire                rst_n,
    input  wire                en,
    input  wire [2**(K-1)-1:0] dec,
    input  wire [K-2:0]        best,
    output reg                 out_bit
);
    localparam NS = 2**(K-1);
    localparam AW = $clog2(D);
    localparam [AW-1:0] TOP = AW'(D - 1);

    reg  [1:0]    wbank;
    reg  [AW-1:0] ptr;
    wire [AW-1:0] rptr = TOP - ptr;              // reads go backwards
    wire [1:0]    tbank = wbank - 2'd1;
    wire [1:0]    dbank = wbank + 2'd1;          // = wbank - 3

    wire [NS-1:0] q [0:3];
    genvar i;
    generate
        for (i = 0; i < 4; i = i + 1) begin : g_bank
            wire we = (wbank == i);
            sp_ram #(.W(NS), .N(D)) u_ram (
                .clk(clk), .en(en), .we(we), .addr(we ? ptr : rptr),
                .din(dec), .dout(q[i]));
        end
    endgenerate

    // RAM data arrives one step after its address, so the trace runs one step
    // behind the pointer: ptr = 1 handles the first word of a bank.
    reg  [1:0]   tsel, dsel;
    reg  [K-2:0] start, tstate, dstate;
    wire         first = (ptr == 1);
    wire [K-2:0] tcur  = first ? start  : tstate;
    wire [K-2:0] dcur  = first ? tstate : dstate;
    wire [NS-1:0] tword = q[tsel];
    wire [NS-1:0] dword = q[dsel];

    // Reorder buffers. The bit of offset i arrives when ptr = D - i.
    reg  [D-1:0]  rev [0:1];
    reg           wsel_q;
    wire          wsel  = first ? !wsel_q : wsel_q;
    wire [AW-1:0] waddr = (ptr == 0) ? {AW{1'b0}} : TOP - ptr + 1'b1;
    wire [AW-1:0] raddr = (ptr == 0) ? TOP : ptr - 1'b1;

    always @(posedge clk) begin
        if (!rst_n) begin
            wbank  <= 2'd0;
            ptr    <= {AW{1'b0}};
            wsel_q <= 1'b0;
        end else if (en) begin
            ptr    <= (ptr == TOP) ? {AW{1'b0}} : ptr + 1'b1;
            wbank  <= (ptr == TOP) ? wbank + 2'd1 : wbank;
            wsel_q <= wsel;
        end
    end

    always @(posedge clk)
        if (en) begin
            tsel <= tbank;
            dsel <= dbank;
            if (ptr == TOP) start <= best;
            tstate <= {tword[tcur], tcur[K-2:1]};
            dstate <= {dword[dcur], dcur[K-2:1]};
            rev[wsel][waddr] <= dcur[0];         // newest bit of the state
            out_bit          <= rev[!wsel][raddr];
        end
endmodule
