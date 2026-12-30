// Traffic light controller for a crossing of a main road and a side road,
// with a pedestrian phase, emergency priority and a night (flashing) mode.
//
// Moore machine. Time is counted in `tick` pulses (for example one per second);
// the state changes only on a tick, so a state with T ticks lasts exactly T.
// All lamp outputs come straight from flip-flops, so they never glitch.
`default_nettype none
module traffic_light #(
    parameter ONEHOT     = 0,   // 0: 3-bit binary states, 1: 8-bit one-hot
    parameter TW         = 5,   // timer width, every time below must fit
    parameter T_MAIN_MIN = 6,   // main green, shortest
    parameter T_MAIN_MAX = 15,  // main green, longest while someone else waits
    parameter T_SIDE_MIN = 4,
    parameter T_SIDE_MAX = 10,
    parameter T_YELLOW   = 3,
    parameter T_ALLRED   = 2,
    parameter T_WALK     = 5,
    parameter T_CLEAR    = 4    // flashing "don't walk": people finish crossing
) (
    input  wire       clk,
    input  wire       rst_n,      // asynchronous, active low
    input  wire       tick,       // time base, one clock wide
    input  wire       car_main,   // a car stands or drives over the detector
    input  wire       car_side,
    input  wire       ped_btn,
    input  wire       emg_main,   // emergency vehicle on the main road
    input  wire       emg_side,
    input  wire       night,      // flashing mode wanted
    output reg  [2:0] main_o,     // {red, yellow, green}
    output reg  [2:0] side_o,
    output reg        walk_o,
    output reg        dont_o,
    output wire       ped_wait_o  // lamp in the push button
);
    localparam SW = (ONEHOT != 0) ? 8 : 3;
    // One byte per state; the binary version uses the lowest 3 bits of each byte.
    localparam [63:0] CODES = (ONEHOT != 0) ? 64'h80_40_20_10_08_04_02_01
                                            : 64'h07_06_05_04_03_02_01_00;
    localparam [SW-1:0] ALLRED = CODES[ 0 +: SW], MAIN_G = CODES[ 8 +: SW],
                        MAIN_Y = CODES[16 +: SW], SIDE_G = CODES[24 +: SW],
                        SIDE_Y = CODES[32 +: SW], WALK   = CODES[40 +: SW],
                        CLEAR  = CODES[48 +: SW], FLASH  = CODES[56 +: SW];
    localparam [1:0] L_MAIN = 0, L_PED = 1, L_SIDE = 2;
    localparam [2:0] RED = 3'b100, YEL = 3'b010, GRN = 3'b001, DARK = 3'b000;

    reg  [SW-1:0] state, next;
    reg  [TW-1:0] cnt;              // ticks already spent in this state
    reg  [1:0]    last, last_n;     // who had the last turn
    reg           side_req, ped_req, blink;

    wire waiting   = side_req || ped_req;
    wire emg_s     = emg_side && !emg_main;          // main road wins a tie
    wire main_min  = cnt >= T_MAIN_MIN[TW-1:0] - 1'b1;
    wire main_max  = cnt >= T_MAIN_MAX[TW-1:0] - 1'b1;
    wire side_min  = cnt >= T_SIDE_MIN[TW-1:0] - 1'b1;
    wire side_max  = cnt >= T_SIDE_MAX[TW-1:0] - 1'b1;

    // 1. next-state logic (only used when tick = 1)
    always @* begin
        next   = state;
        last_n = last;
        case (state)
            MAIN_G: if (main_min && !emg_main &&
                        (emg_s || night || (waiting && (!car_main || main_max)))) next = MAIN_Y;
            MAIN_Y: if (cnt >= T_YELLOW[TW-1:0] - 1'b1) next = ALLRED;
            SIDE_G: if (side_min && (emg_main ||
                        (!emg_s && (night || !car_side || side_max))))            next = SIDE_Y;
            SIDE_Y: if (cnt >= T_YELLOW[TW-1:0] - 1'b1) next = ALLRED;
            WALK:   if (cnt >= T_WALK[TW-1:0] - 1'b1 || emg_main || emg_side)     next = CLEAR;
            CLEAR:  if (cnt >= T_CLEAR[TW-1:0] - 1'b1) next = ALLRED;
            FLASH:  if (!night || emg_main || emg_side)                           next = ALLRED;
            ALLRED: if (cnt >= T_ALLRED[TW-1:0] - 1'b1) begin
                // The only place where the next user of the crossing is chosen.
                if      (emg_main)                    begin next = MAIN_G; last_n = L_MAIN; end
                else if (emg_side)                    begin next = SIDE_G; last_n = L_SIDE; end
                else if (night)                       begin next = FLASH;  last_n = L_SIDE; end
                else if (ped_req  && last == L_MAIN)  begin next = WALK;   last_n = L_PED;  end
                else if (side_req && last != L_SIDE)  begin next = SIDE_G; last_n = L_SIDE; end
                else                                  begin next = MAIN_G; last_n = L_MAIN; end
            end
            default: next = ALLRED;   // an illegal state must end in "all red"
        endcase
    end

    // 2. state register, timer and request memory
    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin
            state <= ALLRED;  cnt <= 0;  last <= L_SIDE;
            side_req <= 1'b0; ped_req <= 1'b0; blink <= 1'b0;
        end else begin
            if (tick) begin
                state <= next;
                last  <= last_n;
                blink <= !blink;
                if (next != state)     cnt <= 0;
                else if (cnt != {TW{1'b1}}) cnt <= cnt + 1'b1;
            end
            // A request is remembered until its own phase starts.
            if (tick && next == SIDE_G)                    side_req <= 1'b0;
            else if (car_side && state != SIDE_G)          side_req <= 1'b1;
            if (tick && next == WALK)                      ped_req  <= 1'b0;
            else if (ped_btn && state != WALK)             ped_req  <= 1'b1;
        end

    // 3. output registers, one clock behind the state
    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin
            main_o <= RED; side_o <= RED; walk_o <= 1'b0; dont_o <= 1'b1;
        end else begin
            main_o <= RED; side_o <= RED; walk_o <= 1'b0; dont_o <= 1'b1;
            case (state)
                MAIN_G: main_o <= GRN;
                MAIN_Y: main_o <= YEL;
                SIDE_G: side_o <= GRN;
                SIDE_Y: side_o <= YEL;
                WALK:   begin walk_o <= 1'b1; dont_o <= 1'b0; end
                CLEAR:  dont_o <= blink;
                FLASH:  begin
                    main_o <= blink ? YEL : DARK;    // main road: drive carefully
                    side_o <= blink ? RED : DARK;    // side road: stop, then go
                    dont_o <= 1'b0;
                end
                default: ;
            endcase
        end

    assign ped_wait_o = ped_req;
endmodule
`default_nettype wire
