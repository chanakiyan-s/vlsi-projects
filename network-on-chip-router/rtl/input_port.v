// One input port: a FIFO and a small state per virtual channel (VC).
//
//   IDLE    the front flit, if any, should be a head. Its route is computed and
//           the VC asks the allocator for a VC on that output port.
//   ACTIVE  output port and output VC are reserved. Flits ask for the crossbar
//           one by one. When the tail leaves, the VC goes back to IDLE.
//
// An orphan flit (a body or tail without a head) is thrown away and its credit
// is returned, so a faulty sender cannot block the VC for ever.
module input_port #(
    parameter V  = 2,
    parameter D  = 4,
    parameter DW = 32,
    parameter XW = 2,
    parameter YW = 2,
    parameter VCW = (V > 1) ? $clog2(V) : 1
) (
    input  wire              clk,
    input  wire              rst_n,
    input  wire [XW-1:0]     my_x,
    input  wire [YW-1:0]     my_y,
    // link from the upstream router
    input  wire              in_valid,
    input  wire [VCW-1:0]    in_vc,
    input  wire [DW+1:0]     in_flit,       // {tail, head, data}
    output reg  [V-1:0]      in_credit,     // one pulse per freed buffer slot
    // VC allocation
    output wire [V-1:0]      va_req,
    output wire [5*V-1:0]    va_port,       // one-hot port per VC
    output wire [V-1:0]      va_yx,
    input  wire [V-1:0]      va_gnt,
    input  wire [V*V-1:0]    va_out_vc,     // one-hot output VC per input VC
    // switch allocation
    output wire [V-1:0]      sa_ready,      // a flit waits and its route is set
    output wire [5*V-1:0]    sa_port,
    output wire [V*V-1:0]    sa_out_vc,
    input  wire [V-1:0]      sa_pop,        // one-hot: this VC won the crossbar
    output reg  [DW+1:0]     sa_flit        // flit of the winning VC
);
    wire [V*(DW+2)-1:0] fronts;

    genvar v;
    generate
        for (v = 0; v < V; v = v + 1) begin : vc
            localparam [31:0] ME = v;
            wire          ne;
            wire [DW+1:0] f;
            wire          head = f[DW];
            wire          tail = f[DW+1];
            reg           active;
            reg  [4:0]    port_q;
            reg  [V-1:0]  ovc_q;
            wire          drop = ne && !active && !head;
            wire          pop  = sa_pop[v] || drop;

            flit_fifo #(.W(DW + 2), .DEPTH(D)) u_fifo (
                .clk(clk), .rst_n(rst_n),
                .push(in_valid && in_vc == ME[VCW-1:0]), .din(in_flit),
                .pop(pop), .front(f), .nonempty(ne));

            route_compute #(.XW(XW), .YW(YW)) u_rc (
                .my_x(my_x), .my_y(my_y),
                .dst_x(f[0 +: XW]), .dst_y(f[XW +: YW]), .yx(f[XW + YW]),
                .port(va_port[5*v +: 5]));

            assign va_req[v] = ne && !active && head;
            assign va_yx[v]  = f[XW + YW];
            assign sa_ready[v]         = ne && active;
            assign sa_port[5*v +: 5]   = port_q;
            assign sa_out_vc[V*v +: V] = ovc_q;
            assign fronts[v*(DW+2) +: DW+2] = f;

            always @(posedge clk or negedge rst_n) begin
                if (!rst_n) begin
                    active <= 1'b0; port_q <= 5'd0; ovc_q <= {V{1'b0}};
                    in_credit[v] <= 1'b0;
                end else begin
                    in_credit[v] <= pop;
                    if (va_gnt[v]) begin
                        active <= 1'b1;
                        port_q <= va_port[5*v +: 5];
                        ovc_q  <= va_out_vc[V*v +: V];
                    end else if (sa_pop[v] && tail)
                        active <= 1'b0;
                end
            end
        end
    endgenerate

    // AND-OR multiplexer: sa_pop is one-hot or zero.
    integer k;
    always @* begin
        sa_flit = {(DW+2){1'b0}};
        for (k = 0; k < V; k = k + 1)
            sa_flit = sa_flit | (fronts[k*(DW+2) +: DW+2] & {(DW+2){sa_pop[k]}});
    end
endmodule
