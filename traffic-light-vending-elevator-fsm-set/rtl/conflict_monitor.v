// Independent safety check of the lamps. It knows nothing about the controller
// states: it sees only what the drivers see. A fault is remembered until reset.
`default_nettype none
module conflict_monitor #(
    parameter T_YELLOW = 3,     // shortest legal yellow, in ticks
    parameter DARK_MAX = 3      // a signal may be dark for fewer than this many ticks
) (
    input  wire       clk,
    input  wire       rst_n,
    input  wire       tick,
    input  wire [2:0] main_i,   // {red, yellow, green}
    input  wire [2:0] side_i,
    input  wire       walk_i,
    output reg        fault,
    output reg  [2:0] cause     // 1 conflict, 2 two lamps, 3 dark, 4 yellow missing or short
);
    reg [2:0] main_q, side_q;
    reg [2:0] dark_m, dark_s, yel_m, yel_s;     // ticks seen, saturating
    reg       was_go_m, was_go_s;               // the lamp was green and has not been red or dark since

    wire go_m = main_i[1] || main_i[0];
    wire go_s = side_i[1] || side_i[0];
    wire conflict = (go_m && go_s) || (walk_i && (go_m || go_s));
    wire two_m    = (main_i & (main_i - 3'd1)) != 0;
    wire two_s    = (side_i & (side_i - 3'd1)) != 0;
    wire dark     = dark_m >= DARK_MAX[2:0] || dark_s >= DARK_MAX[2:0];
    // Green must be followed by yellow, and a yellow after a green must be long enough.
    // The flashing yellow of the night mode does not follow a green and is not measured.
    wire skip_m   = (main_q == 3'b001 && main_i != 3'b001 && main_i != 3'b010) ||
                    (was_go_m && main_q == 3'b010 && main_i != 3'b010 && yel_m < T_YELLOW[2:0]);
    wire skip_s   = (side_q == 3'b001 && side_i != 3'b001 && side_i != 3'b010) ||
                    (was_go_s && side_q == 3'b010 && side_i != 3'b010 && yel_s < T_YELLOW[2:0]);

    function [2:0] count(input [2:0] c, input run, input t);
        count = !run ? 3'd0 : (t && c != 3'd7) ? c + 3'd1 : c;
    endfunction

    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin
            main_q <= 3'b100; side_q <= 3'b100;
            {dark_m, dark_s, yel_m, yel_s} <= 0;
            was_go_m <= 1'b0; was_go_s <= 1'b0;
            fault <= 1'b0; cause <= 3'd0;
        end else begin
            main_q <= main_i;
            side_q <= side_i;
            was_go_m <= main_i[0] || (was_go_m && main_i[1]);
            was_go_s <= side_i[0] || (was_go_s && side_i[1]);
            dark_m <= count(dark_m, main_i == 0,      tick);
            dark_s <= count(dark_s, side_i == 0,      tick);
            yel_m  <= count(yel_m,  main_i == 3'b010, tick);
            yel_s  <= count(yel_s,  side_i == 3'b010, tick);
            if (!fault && (conflict || two_m || two_s || dark || skip_m || skip_s)) begin
                fault <= 1'b1;
                cause <= conflict ? 3'd1 : (two_m || two_s) ? 3'd2 : dark ? 3'd3 : 3'd4;
            end
        end
endmodule
`default_nettype wire
