// NX x NY mesh of noc_router. Node number = y * NX + x. Only the Local ports
// come out. Links on the border of the mesh are tied off; a destination that is
// outside the mesh is not allowed (the packet would be stuck at the border).
module noc_mesh #(
    parameter NX = 4,
    parameter NY = 4,
    parameter V  = 2,
    parameter D  = 4,
    parameter DW = 32,
    parameter O1TURN = 0,
    parameter XW  = (NX > 1) ? $clog2(NX) : 1,
    parameter YW  = (NY > 1) ? $clog2(NY) : 1,
    parameter VCW = (V > 1) ? $clog2(V) : 1
) (
    input  wire                      clk,
    input  wire                      rst_n,
    // into the network
    input  wire [NX*NY-1:0]          inj_valid,
    input  wire [NX*NY*VCW-1:0]      inj_vc,
    input  wire [NX*NY*(DW+2)-1:0]   inj_flit,
    output wire [NX*NY*V-1:0]        inj_credit,
    // out of the network
    output wire [NX*NY-1:0]          ej_valid,
    output wire [NX*NY*VCW-1:0]      ej_vc,
    output wire [NX*NY*(DW+2)-1:0]   ej_flit,
    input  wire [NX*NY*V-1:0]        ej_credit
);
    localparam FW = DW + 2;
    localparam L = 0, N = 1, E = 2, S = 3, W = 4;

    // What each router drives, indexed [node*5 + port].
    wire [NX*NY*5-1:0]     ov;
    wire [NX*NY*5*VCW-1:0] oc;
    wire [NX*NY*5*FW-1:0]  of;
    wire [NX*NY*5*V-1:0]   cr;

    genvar x, y;
    generate
        for (y = 0; y < NY; y = y + 1) begin : row
            for (x = 0; x < NX; x = x + 1) begin : col
                localparam ME = y*NX + x;
                localparam [31:0] X32 = x, Y32 = y;
                wire [4:0]       iv;
                wire [5*VCW-1:0] ic;
                wire [5*FW-1:0]  ifl;
                wire [5*V-1:0]   ocr;

                assign iv [L]            = inj_valid[ME];
                assign ic [L*VCW +: VCW] = inj_vc[ME*VCW +: VCW];
                assign ifl[L*FW +: FW]   = inj_flit[ME*FW +: FW];
                assign ocr[L*V +: V]     = ej_credit[ME*V +: V];
                assign inj_credit[ME*V +: V] = cr[(ME*5+L)*V +: V];
                assign ej_valid[ME]          = ov[ME*5+L];
                assign ej_vc[ME*VCW +: VCW]  = oc[(ME*5+L)*VCW +: VCW];
                assign ej_flit[ME*FW +: FW]  = of[(ME*5+L)*FW +: FW];

                // My North input is what the northern neighbour sends South, and
                // so on. The credit of a link runs against its flits.
                if (y < NY-1) begin : n
                    localparam J = (ME + NX)*5 + S;
                    assign iv[N] = ov[J];                 assign ic[N*VCW +: VCW] = oc[J*VCW +: VCW];
                    assign ifl[N*FW +: FW] = of[J*FW +: FW]; assign ocr[N*V +: V] = cr[J*V +: V];
                end else begin : n_edge
                    assign iv[N] = 1'b0;                  assign ic[N*VCW +: VCW] = {VCW{1'b0}};
                    assign ifl[N*FW +: FW] = {FW{1'b0}};  assign ocr[N*V +: V] = {V{1'b0}};
                end
                if (x < NX-1) begin : e
                    localparam J = (ME + 1)*5 + W;
                    assign iv[E] = ov[J];                 assign ic[E*VCW +: VCW] = oc[J*VCW +: VCW];
                    assign ifl[E*FW +: FW] = of[J*FW +: FW]; assign ocr[E*V +: V] = cr[J*V +: V];
                end else begin : e_edge
                    assign iv[E] = 1'b0;                  assign ic[E*VCW +: VCW] = {VCW{1'b0}};
                    assign ifl[E*FW +: FW] = {FW{1'b0}};  assign ocr[E*V +: V] = {V{1'b0}};
                end
                if (y > 0) begin : s
                    localparam J = (ME - NX)*5 + N;
                    assign iv[S] = ov[J];                 assign ic[S*VCW +: VCW] = oc[J*VCW +: VCW];
                    assign ifl[S*FW +: FW] = of[J*FW +: FW]; assign ocr[S*V +: V] = cr[J*V +: V];
                end else begin : s_edge
                    assign iv[S] = 1'b0;                  assign ic[S*VCW +: VCW] = {VCW{1'b0}};
                    assign ifl[S*FW +: FW] = {FW{1'b0}};  assign ocr[S*V +: V] = {V{1'b0}};
                end
                if (x > 0) begin : w
                    localparam J = (ME - 1)*5 + E;
                    assign iv[W] = ov[J];                 assign ic[W*VCW +: VCW] = oc[J*VCW +: VCW];
                    assign ifl[W*FW +: FW] = of[J*FW +: FW]; assign ocr[W*V +: V] = cr[J*V +: V];
                end else begin : w_edge
                    assign iv[W] = 1'b0;                  assign ic[W*VCW +: VCW] = {VCW{1'b0}};
                    assign ifl[W*FW +: FW] = {FW{1'b0}};  assign ocr[W*V +: V] = {V{1'b0}};
                end

                noc_router #(.V(V), .D(D), .DW(DW), .XW(XW), .YW(YW), .O1TURN(O1TURN)) u_r (
                    .clk(clk), .rst_n(rst_n), .my_x(X32[XW-1:0]), .my_y(Y32[YW-1:0]),
                    .in_valid(iv), .in_vc(ic), .in_flit(ifl), .in_credit(cr[ME*5*V +: 5*V]),
                    .out_valid(ov[ME*5 +: 5]), .out_vc(oc[ME*5*VCW +: 5*VCW]),
                    .out_flit(of[ME*5*FW +: 5*FW]), .out_credit(ocr));
            end
        end
    endgenerate
endmodule
