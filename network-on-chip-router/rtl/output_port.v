// One output port. It owns everything about the buffers of the NEXT router:
//   busy[v]    output VC v is reserved by a packet whose tail has not left yet
//   credit[v]  free slots in the buffer of VC v in the next router
// It also hands out free VCs (VC allocation) and arbitrates the input ports
// that want this output (second stage of switch allocation).
module output_port #(
    parameter V     = 2,
    parameter D     = 4,
    parameter DW    = 32,
    parameter SPLIT = 0,            // 1: XY packets use the lower half of the
                                    //    VCs, YX packets the upper half
    parameter VCW = (V > 1) ? $clog2(V) : 1
) (
    input  wire              clk,
    input  wire              rst_n,
    // VC allocation: all 5*V input VCs, already filtered to this port
    input  wire [5*V-1:0]    va_req,
    input  wire [5*V-1:0]    va_yx,
    output wire [5*V-1:0]    va_gnt,
    output wire [V-1:0]      va_out_vc,     // VC given to the winner
    // switch allocation: one candidate per input port
    input  wire [4:0]        sw_req,
    output wire [4:0]        sw_gnt,
    input  wire [5*V-1:0]    sw_vc,         // one-hot output VC per input port
    input  wire [5*(DW+2)-1:0] sw_flit,
    output wire [V-1:0]      has_credit,
    // link to the downstream router
    output reg               out_valid,
    output reg  [VCW-1:0]    out_vc,
    output reg  [DW+1:0]     out_flit,
    input  wire [V-1:0]      out_credit
);
    localparam CW = $clog2(D + 1);
    localparam [31:0] D32 = D;
    localparam [V-1:0] ONE = 1;

    // ------------------------------ VC allocation ------------------------------
    // Which VCs may a packet of each kind use?
    wire [V-1:0] set_xy, set_yx;
    genvar g;
    generate
        for (g = 0; g < V; g = g + 1) begin : cls
            assign set_xy[g] = (SPLIT == 0) || (g <  V / 2);
            assign set_yx[g] = (SPLIT == 0) || (g >= V / 2);
        end
    endgenerate

    reg  [V-1:0]   busy;
    wire [V-1:0]   free_xy = ~busy & set_xy;
    wire [V-1:0]   free_yx = ~busy & set_yx;
    wire [5*V-1:0] can_win = va_req & ((va_yx & {5*V{|free_yx}}) | (~va_yx & {5*V{|free_xy}}));
    rr_arb #(.N(5*V)) u_va (.clk(clk), .rst_n(rst_n), .req(can_win), .advance(1'b1), .gnt(va_gnt));

    wire           win_yx = |(va_gnt & va_yx);
    wire [V-1:0]   pool   = win_yx ? free_yx : free_xy;
    assign va_out_vc = pool & (~pool + ONE);        // lowest free VC
    wire [V-1:0]   take   = (|va_gnt) ? va_out_vc : {V{1'b0}};

    // ---------------------------- switch allocation ----------------------------
    rr_arb #(.N(5)) u_sa (.clk(clk), .rst_n(rst_n), .req(sw_req), .advance(1'b1), .gnt(sw_gnt));

    reg [V-1:0]  send_vc;       // one-hot VC of the flit that is sent now
    reg [DW+1:0] flit_mux;
    integer i;
    always @* begin
        send_vc  = {V{1'b0}};
        flit_mux = {(DW+2){1'b0}};
        for (i = 0; i < 5; i = i + 1) begin
            send_vc  = send_vc  | (sw_vc[i*V +: V]             & {V{sw_gnt[i]}});
            flit_mux = flit_mux | (sw_flit[i*(DW+2) +: DW+2] & {(DW+2){sw_gnt[i]}});
        end
    end
    wire [V-1:0] release_vc = flit_mux[DW+1] ? send_vc : {V{1'b0}};

    // ----------------------------- credits and state ---------------------------
    generate
        for (g = 0; g < V; g = g + 1) begin : st
            reg [CW-1:0] credit;
            assign has_credit[g] = (credit != 0);
            always @(posedge clk or negedge rst_n)
                if (!rst_n) begin
                    credit  <= D32[CW-1:0];
                    busy[g] <= 1'b0;
                end else begin
                    case ({out_credit[g], send_vc[g]})
                        2'b10:   credit <= credit + 1'b1;
                        2'b01:   credit <= credit - 1'b1;
                        default: credit <= credit;
                    endcase
                    if (take[g])            busy[g] <= 1'b1;
                    else if (release_vc[g]) busy[g] <= 1'b0;
                end
        end
    endgenerate

    reg [VCW-1:0] send_idx;
    always @* begin
        send_idx = {VCW{1'b0}};
        for (i = 0; i < V; i = i + 1)
            if (send_vc[i]) send_idx = send_idx | i[VCW-1:0];
    end

    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin
            out_valid <= 1'b0; out_vc <= {VCW{1'b0}}; out_flit <= {(DW+2){1'b0}};
        end else begin
            out_valid <= |sw_gnt;
            if (|sw_gnt) begin              // hold the wires still when idle
                out_vc   <= send_idx;
                out_flit <= flit_mux;
            end
        end
endmodule
