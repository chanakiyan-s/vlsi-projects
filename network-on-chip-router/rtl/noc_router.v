// Five-port wormhole router with virtual channels and credit flow control.
//
// Ports:  0 Local, 1 North, 2 East, 3 South, 4 West.
// Flit:   {tail, head, data[DW-1:0]}. Head data: [XW-1:0] destination x, then
//         YW bits destination y, then one bit yx. The rest is free for the user.
//
// Clock by clock, for a head flit on an empty router:
//   1  the flit is on the input wires and is written into its FIFO
//   2  route computation and VC allocation
//   3  switch allocation, crossbar, output register
//   4  the flit is on the output wires      ->  3 clocks per router
//
// O1TURN = 0: the yx bit is honoured by the route logic but any VC may be used.
//             Safe from deadlock only if every packet has the same yx value.
// O1TURN = 1: XY packets use the lower half of the VCs, YX packets the upper
//             half, so both kinds can be mixed safely. Needs V >= 2.
module noc_router #(
    parameter V  = 2,               // virtual channels per port
    parameter D  = 5,               // flits of buffer per VC (5 covers the credit loop)
    parameter DW = 32,
    parameter XW = 2,
    parameter YW = 2,
    parameter O1TURN = 0,
    parameter VCW = (V > 1) ? $clog2(V) : 1
) (
    input  wire                  clk,
    input  wire                  rst_n,
    input  wire [XW-1:0]         my_x,
    input  wire [YW-1:0]         my_y,

    input  wire [4:0]            in_valid,
    input  wire [5*VCW-1:0]      in_vc,
    input  wire [5*(DW+2)-1:0]   in_flit,
    output wire [5*V-1:0]        in_credit,

    output wire [4:0]            out_valid,
    output wire [5*VCW-1:0]      out_vc,
    output wire [5*(DW+2)-1:0]   out_flit,
    input  wire [5*V-1:0]        out_credit
);
    localparam FW = DW + 2;

    // Per input VC
    wire [5*V-1:0]   va_req, va_yx, sa_ready, sa_pop;
    wire [25*V-1:0]  va_port, sa_port;
    wire [5*V*V-1:0] sa_ovc;
    // Per input port
    wire [5*V-1:0]   cand_vc;               // VC proposed by each input (one-hot)
    wire [25-1:0]    cand_port;             // where that VC wants to go
    wire [5*V-1:0]   cand_ovc;
    wire [5*FW-1:0]  cand_flit;
    wire [4:0]       in_won;                // the proposal was accepted
    // Per output port
    wire [25*V-1:0]  va_gnt_o;              // [output][input VC]
    wire [5*V-1:0]   va_ovc_o;
    wire [24:0]      sw_gnt_o;              // [output][input]
    wire [5*V-1:0]   has_credit;

    genvar i, o, v;
    generate
        for (i = 0; i < 5; i = i + 1) begin : in
            wire [V-1:0]   gnt;
            wire [V*V-1:0] gnt_ovc;
            wire [V-1:0]   want;

            // Collect the VC allocation result from the five output ports.
            for (v = 0; v < V; v = v + 1) begin : vc
                wire [4:0]   from_o;
                wire [4:0] ok;              // credit available at output o?
                for (o = 0; o < 5; o = o + 1) begin : op
                    assign from_o[o]   = va_gnt_o[o*5*V + i*V + v];
                    assign ok[o] = sa_port[(i*V + v)*5 + o] &&
                                   (|(sa_ovc[(i*V + v)*V +: V] & has_credit[o*V +: V]));
                end
                assign gnt[v]             = |from_o;
                assign gnt_ovc[v*V +: V]  = (va_ovc_o[0*V +: V] & {V{from_o[0]}})
                                          | (va_ovc_o[1*V +: V] & {V{from_o[1]}})
                                          | (va_ovc_o[2*V +: V] & {V{from_o[2]}})
                                          | (va_ovc_o[3*V +: V] & {V{from_o[3]}})
                                          | (va_ovc_o[4*V +: V] & {V{from_o[4]}});
                assign want[v]            = sa_ready[i*V + v] && (|ok);
            end

            input_port #(.V(V), .D(D), .DW(DW), .XW(XW), .YW(YW)) u_in (
                .clk(clk), .rst_n(rst_n), .my_x(my_x), .my_y(my_y),
                .in_valid(in_valid[i]), .in_vc(in_vc[i*VCW +: VCW]),
                .in_flit(in_flit[i*FW +: FW]), .in_credit(in_credit[i*V +: V]),
                .va_req(va_req[i*V +: V]), .va_port(va_port[i*V*5 +: V*5]),
                .va_yx(va_yx[i*V +: V]), .va_gnt(gnt), .va_out_vc(gnt_ovc),
                .sa_ready(sa_ready[i*V +: V]), .sa_port(sa_port[i*V*5 +: V*5]),
                .sa_out_vc(sa_ovc[i*V*V +: V*V]), .sa_pop(sa_pop[i*V +: V]),
                .sa_flit(cand_flit[i*FW +: FW]));

            // Switch allocation, stage 1: each input port proposes one VC. Its
            // priority moves on only if the proposal also wins stage 2.
            rr_arb #(.N(V)) u_sa1 (.clk(clk), .rst_n(rst_n), .req(want),
                .advance(in_won[i]), .gnt(cand_vc[i*V +: V]));

            reg [4:0]   cp;
            reg [V-1:0] cv;
            integer k;
            always @* begin
                cp = 5'd0; cv = {V{1'b0}};
                for (k = 0; k < V; k = k + 1) begin
                    cp = cp | (sa_port[(i*V + k)*5 +: 5] & {5{cand_vc[i*V + k]}});
                    cv = cv | (sa_ovc[(i*V + k)*V +: V]  & {V{cand_vc[i*V + k]}});
                end
            end
            assign cand_port[i*5 +: 5] = cp;
            assign cand_ovc[i*V +: V]  = cv;
            assign in_won[i] = sw_gnt_o[0*5+i] | sw_gnt_o[1*5+i] | sw_gnt_o[2*5+i]
                             | sw_gnt_o[3*5+i] | sw_gnt_o[4*5+i];
            assign sa_pop[i*V +: V] = cand_vc[i*V +: V] & {V{in_won[i]}};
        end

        for (o = 0; o < 5; o = o + 1) begin : out
            wire [5*V-1:0] vreq;
            wire [4:0]     sreq;
            for (i = 0; i < 5; i = i + 1) begin : ip
                assign sreq[i] = cand_port[i*5 + o];
                for (v = 0; v < V; v = v + 1) begin : vc
                    assign vreq[i*V + v] = va_req[i*V + v] && va_port[(i*V + v)*5 + o];
                end
            end
            // Stage 2: the output picks one input. Same place for the credits.
            output_port #(.V(V), .D(D), .DW(DW), .SPLIT(O1TURN)) u_out (
                .clk(clk), .rst_n(rst_n),
                .va_req(vreq), .va_yx(va_yx), .va_gnt(va_gnt_o[o*5*V +: 5*V]),
                .va_out_vc(va_ovc_o[o*V +: V]),
                .sw_req(sreq), .sw_gnt(sw_gnt_o[o*5 +: 5]), .sw_vc(cand_ovc),
                .sw_flit(cand_flit), .has_credit(has_credit[o*V +: V]),
                .out_valid(out_valid[o]), .out_vc(out_vc[o*VCW +: VCW]),
                .out_flit(out_flit[o*FW +: FW]), .out_credit(out_credit[o*V +: V]));
        end
    endgenerate
endmodule
