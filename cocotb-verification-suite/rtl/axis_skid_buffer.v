// Two-entry AXI4-Stream register slice ("skid buffer").
// Every output comes from a flip-flop, so no combinational path crosses the
// block, and it still moves one beat per cycle.
module axis_skid_buffer #(
    parameter W = 37
) (
    input  wire         clk,
    input  wire         rst_n,
    input  wire         s_valid,
    output wire         s_ready,
    input  wire [W-1:0] s_data,
    output wire         m_valid,
    input  wire         m_ready,
    output wire [W-1:0] m_data
);
    reg         main_v, skid_v;
    reg [W-1:0] main_d, skid_d;

    assign s_ready = !skid_v;
    assign m_valid = main_v;
    assign m_data  = main_d;

    wire s_fire   = s_valid && s_ready;
    wire main_adv = !main_v || m_ready;       // the main register can take a new beat

    always @(posedge clk) begin
        if (!rst_n) begin
            main_v <= 1'b0;
            skid_v <= 1'b0;
        end else if (main_adv) begin
            main_v <= skid_v || s_fire;       // the older beat (in skid) goes first
            skid_v <= 1'b0;
        end else if (s_fire) begin
            skid_v <= 1'b1;                   // stalled: park the beat already accepted
        end
    end

    always @(posedge clk) begin               // data path needs no reset
        if (main_adv) main_d <= skid_v ? skid_d : s_data;
        if (s_fire)   skid_d <= s_data;
    end
endmodule
