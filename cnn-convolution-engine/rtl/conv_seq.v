// Work sequencer. For every window it walks through the output channels in
// groups of PO, and inside each group through all input channels.
//
// The arithmetic pipeline behind it never stalls. Instead, a group starts only
// if the output FIFO has room for all its results (credit flow control).
module conv_seq #(
    parameter PO      = 4,
    parameter MAXCIN  = 32,
    parameter MAXCOUT = 32,
    parameter WDEPTH  = 256,
    parameter FD      = 32,
    parameter CW      = $clog2(MAXCIN + 1),
    parameter OW      = $clog2(MAXCOUT + 1),
    parameter NW      = $clog2(PO + 1),
    parameter WA      = $clog2(WDEPTH),
    parameter BA      = (MAXCIN > 1) ? $clog2(MAXCIN) : 1
) (
    input  wire          clk,
    input  wire          rst_n,

    input  wire [CW-1:0] cin,
    input  wire [OW-1:0] cout,
    input  wire          dw,            // depthwise: output c uses input c only

    input  wire          win_valid,
    output wire          win_take,
    input  wire          win_skip,
    input  wire [1:0]    win_bank,
    input  wire [3:0]    win_mask,
    input  wire          fifo_pop,      // gives one credit back

    output wire          iss_valid,     // one MAC step in all lanes
    output wire          iss_first,
    output wire          iss_last,
    output wire [NW-1:0] iss_lanes,     // results this group will deliver
    output wire [BA-1:0] iss_ci,
    output wire [WA-1:0] iss_wa,
    output reg  [1:0]    iss_bank,
    output reg  [3:0]    iss_mask
);
    localparam SW = (CW > NW) ? CW : NW;
    localparam FW = $clog2(FD + 1);

    reg          act;
    reg [SW-1:0] slot;                  // step inside the group
    reg [OW-1:0] left;                  // output channels still to do
    reg [CW-1:0] dw_ci;
    reg [WA-1:0] wa;
    reg [FW-1:0] credit;
    reg          room;                  // credit >= PO

    // Size of the next group, prepared one step early so that the long chain
    // "how many are left -> how many lanes -> is this the end" is cut in two.
    reg  [NW-1:0] lanes;
    reg           last_grp;
    reg  [SW-1:0] slot_end;
    // A new window can only follow an idle clock or a last group. Both are known
    // early, so the choice does not have to wait for win_take.
    wire [OW-1:0] left_n  = (!act || last_grp) ? cout : left - OW'(lanes);
    wire          small_n = (32'(left_n) <= PO);

    // Settings do not change during an image, so "minus 1" can sit in a register.
    reg  [SW-1:0] cin_m1;
    always @(posedge clk) cin_m1 <= SW'(cin) - 1'b1;

    // Results leave one per clock, so a group must last at least `lanes` clocks.
    wire [SW-1:0] lanes_n1 = small_n ? SW'(left_n) - 1'b1 : SW'(PO - 1);
    wire [SW-1:0] slot_n   = dw ? {SW{1'b0}} : (lanes_n1 > cin_m1) ? lanes_n1 : cin_m1;

    wire can     = (slot != 0) || room;
    wire adv     = act && can;
    wire [FW-1:0] credit_n = credit - ((adv && slot == 0) ? FW'(lanes) : {FW{1'b0}}) + FW'(fifo_pop);
    wire grp_end = adv && (slot == slot_end);
    wire win_end = grp_end && last_grp;

    assign win_take  = win_valid && (!act || win_end);

    assign iss_valid = adv && (dw || slot <= cin_m1);
    assign iss_first = (slot == 0);
    assign iss_last  = dw || (slot == cin_m1);
    assign iss_lanes = lanes;
    assign iss_ci    = dw ? dw_ci[BA-1:0] : slot[BA-1:0];
    assign iss_wa    = wa;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            act <= 1'b0; slot <= 0; left <= 0; dw_ci <= 0; wa <= 0; lanes <= 0; last_grp <= 1'b0; slot_end <= 0;
            credit <= FW'(FD); room <= 1'b1;
        end else begin
            if (win_take) begin
                act   <= !win_skip;
                slot  <= 0;
                dw_ci <= 0;
                wa    <= 0;
            end else if (adv) begin
                slot <= grp_end ? {SW{1'b0}} : slot + 1'b1;
                if (iss_valid) wa <= wa + 1'b1;
                if (grp_end)   dw_ci <= dw_ci + 1'b1;
                if (win_end) act <= 1'b0;
            end
            if (win_take || grp_end) begin
                left     <= left_n;
                slot_end <= slot_n;
                lanes    <= (dw || PO == 1) ? NW'(1) : small_n ? NW'(left_n) : NW'(PO);
                last_grp <= dw ? (left_n == 1) : small_n;
            end
            credit <= credit_n;
            room   <= (32'(credit_n) >= PO);
        end
    end

    always @(posedge clk) if (win_take) begin
        iss_bank <= win_bank;
        iss_mask <= win_mask;
    end
endmodule
