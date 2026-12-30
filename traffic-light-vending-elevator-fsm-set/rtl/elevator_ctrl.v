// Elevator controller for one car and N floors, collective control ("LOOK"):
// keep going in one direction while there are calls ahead, answer the calls on
// the way that go in the same direction, then turn round.
//
// Moore machine with 7 states. The door command and the motor are never on
// together, and the motor is also gated by the door contact in plain logic.
`default_nettype none
module elevator_ctrl #(
    parameter N        = 6,
    parameter FW       = 3,        // bits of a floor number
    parameter T_DWELL  = 4,        // ticks the door stays open after the last event
    parameter T_CLOSE  = 2,        // the close button works only after this many ticks, so people can get out
    parameter T_HOLD   = 12,       // after this many ticks, buttons no longer hold the door
    parameter T_TRAVEL = 20        // ticks without a floor sensor before the motor is stopped
) (
    input  wire          clk,
    input  wire          rst_n,
    input  wire          tick,
    input  wire [N-1:0]  btn_up,        // hall buttons
    input  wire [N-1:0]  btn_dn,
    input  wire [N-1:0]  btn_car,       // buttons in the car
    input  wire          btn_open,
    input  wire          btn_close,
    input  wire          obstruct,      // light barrier in the door
    input  wire          overload,
    input  wire          fire,          // return to floor 0 and stay there
    input  wire [N-1:0]  sns,           // floor sensors, high while the car is level
    input  wire          door_opened,   // end switches of the door
    input  wire          door_closed,
    output wire          motor_up,
    output wire          motor_dn,
    output wire          door_open,     // 1: drive open, 0: drive closed
    output reg  [FW-1:0] floor,         // last floor seen
    output wire          lamp_up,       // direction arrows at the floor
    output wire          lamp_dn,
    output reg  [N-1:0]  call_up,       // remembered calls = button lamps
    output reg  [N-1:0]  call_dn,
    output reg  [N-1:0]  call_car,
    output wire          fault
);
    localparam [2:0] HOME = 0, IDLE = 1, MOVE = 2, OPENING = 3, OPEN = 4, CLOSING = 5, FAULT = 6;
    localparam [N-1:0] ONE = 1;

    reg  [2:0]   state;
    reg          up;                    // direction of travel, or direction being served
    reg  [N-1:0] up_q, dn_q, car_q;     // for edge detection
    reg          open_q;
    reg  [5:0]   timer, hold;

    // ---- where is the car? --------------------------------------------------
    wire         at_floor = sns != 0;
    wire         one_sns  = (sns & (sns - ONE)) == 0;
    reg [FW-1:0] sns_idx;
    integer k;
    always @* begin
        sns_idx = 0;
        for (k = 0; k < N; k = k + 1) if (sns[k]) sns_idx = k[FW-1:0];
    end
    wire          arrive = at_floor && sns_idx != floor;
    wire [FW-1:0] f      = (state == MOVE && arrive) ? sns_idx : floor;
    wire          bad_sns = !one_sns ||
                  (arrive && (up ? sns_idx != floor + 1'b1 : sns_idx + 1'b1 != floor));

    // ---- calls seen from floor f --------------------------------------------
    wire [N-1:0] here  = ONE << f;
    wire [N-1:0] below_m = here - ONE;              // ones below f
    wire [N-1:0] above_m = ~(below_m | here);
    wire [N-1:0] calls = call_up | call_dn | call_car;
    wire above  = |(calls & above_m);
    wire below  = |(calls & below_m);
    wire h_up   = |(call_up  & here);
    wire h_dn   = |(call_dn  & here);
    wire h_car  = |(call_car & here);
    wire ahead  = up ? above : below;
    wire h_dir  = up ? h_up : h_dn;
    wire h_any  = h_up || h_dn || h_car;

    // ---- buttons: only a new press counts, so a stuck button cannot hold the lift
    localparam [N-1:0] TOP = ONE << (N - 1);
    wire [N-1:0] new_up  = btn_up  & ~up_q  & ~TOP; // no "up" on the top floor
    wire [N-1:0] new_dn  = btn_dn  & ~dn_q  & ~ONE; // no "down" on the ground floor
    wire [N-1:0] new_car = btn_car & ~car_q;
    wire at_open  = state == OPENING || state == OPEN;
    wire press    = |(new_car & here) || |((up ? new_up : new_dn) & here) || (btn_open && !open_q);
    wire patient  = hold < T_HOLD[5:0];             // buttons may still hold the door
    wire reopen   = obstruct || overload || (press && patient && !fire);
    wire recalled = fire && f == 0;

    // ---- open the door here? In which direction do we serve? -----------------
    wire behind = up ? below : above;
    wire h_opp  = up ? h_dn  : h_up;
    // Standing with the door closed, or arriving at a floor
    wire stop_idle   = h_any;
    wire stop_arrive = h_car || h_dir || (!ahead && h_any);
    wire turn_a      = !(ahead || h_dir) && (h_opp || behind);
    // Door just closed: first go on, then turn round (calls here, then calls behind).
    // Every such step changes the direction, so nobody at this floor can keep the lift for ever.
    wire stop_closed = !ahead && (h_opp || (!behind && h_any));
    wire turn_c      = h_opp;

    wire start_open = !fire && ((state == IDLE    && stop_idle) ||
                                (state == MOVE    && arrive && !bad_sns && stop_arrive) ||
                                (state == CLOSING && door_closed && !reopen && stop_closed));
    wire open_up    = up ^ ((state == CLOSING) ? turn_c : turn_a);

    wire idle_open  = state == IDLE && !start_open && (!door_closed || (btn_open && !open_q && !fire));
    wire do_close   = state == OPEN && !reopen && !recalled && (timer >= T_DWELL[5:0] || (btn_close && timer >= T_CLOSE[5:0]) || fire);
    wire do_reopen  = state == CLOSING && (reopen || recalled);

    // While the door command is "open", the call in the car and the hall call of the served
    // direction are answered. A press in the very clock in which the door starts to close is kept.
    wire serve_now = start_open || idle_open || do_reopen || (at_open && !do_close);
    wire dir_now   = start_open ? open_up : up;
    wire [N-1:0] clr_car = serve_now ? here : {N{1'b0}};
    wire [N-1:0] clr_up  = (serve_now &&  dir_now) ? here : {N{1'b0}};
    wire [N-1:0] clr_dn  = (serve_now && !dir_now) ? here : {N{1'b0}};

    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin
            state <= HOME; up <= 1'b0; floor <= 0; timer <= 0; hold <= 0;
            call_up <= 0; call_dn <= 0; call_car <= 0;
            up_q <= 0; dn_q <= 0; car_q <= 0; open_q <= 1'b0;
        end else begin
            up_q <= btn_up; dn_q <= btn_dn; car_q <= btn_car; open_q <= btn_open;
            if (fire || state == HOME || state == FAULT) begin
                call_up <= 0; call_dn <= 0; call_car <= 0;
            end else begin
                call_up  <= (call_up  | new_up ) & ~clr_up;
                call_dn  <= (call_dn  | new_dn ) & ~clr_dn;
                call_car <= (call_car | new_car) & ~clr_car;
            end

            if (tick && timer != 6'h3f) timer <= timer + 1'b1;
            if (tick && hold  != 6'h3f) hold  <= hold  + 1'b1;

            case (state)
                // Position unknown after reset: close the door, go down to the first sensor
                HOME: if (!door_closed)              timer <= 0;
                      else if (!one_sns)             state <= FAULT;
                      else if (at_floor) begin       floor <= sns_idx; state <= IDLE; end
                      else if (timer >= T_TRAVEL[5:0]) state <= FAULT;
                IDLE: begin
                    timer <= 0; hold <= 0;
                    if (start_open) begin up <= open_up; state <= OPENING; end
                    else if (idle_open)              state <= OPENING;   // button, or someone pulled the door
                    else if (fire) begin
                        if (floor == 0)              state <= OPENING;
                        else begin up <= 1'b0;       state <= MOVE; end
                    end
                    else if (ahead)                  state <= MOVE;
                    else if (behind) begin up <= !up; state <= MOVE; end
                end
                MOVE: if (!door_closed || bad_sns || timer >= T_TRAVEL[5:0]) state <= FAULT;
                      else if (arrive) begin
                          floor <= sns_idx; timer <= 0; hold <= 0;
                          if (start_open) begin up <= open_up; state <= OPENING; end
                          else if (recalled || (fire && up) || (!fire && !ahead)) state <= IDLE;
                      end
                OPENING: begin
                    timer <= 0;
                    if (door_opened) state <= OPEN;
                end
                OPEN: if (reopen)                    timer <= 0;
                      else if (do_close)             state <= CLOSING;
                CLOSING:
                    if (do_reopen)                   begin timer <= 0; state <= OPENING; end
                    else if (door_closed) begin
                        timer <= 0; hold <= 0;
                        if (fire)                    state <= IDLE;
                        else if (ahead)              state <= MOVE;
                        else if (start_open) begin up <= open_up; state <= OPENING; end
                        else if (behind) begin up <= !up; state <= MOVE; end
                        else                         state <= IDLE;
                    end
                default: state <= FAULT;             // stays until reset
            endcase
        end

    // ---- Moore outputs --------------------------------------------------------
    // The door contact is a second, independent lock: door not closed = motor off, at once.
    assign motor_up  = state == MOVE && up && door_closed;
    assign motor_dn  = ((state == MOVE && !up) || (state == HOME && !at_floor)) && door_closed;
    assign door_open = at_open || (state == HOME && !door_closed && obstruct && at_floor);
    assign lamp_up   = (at_open || state == CLOSING) &&  up && !fire;
    assign lamp_dn   = (at_open || state == CLOSING) && !up && !fire;
    assign fault     = state == FAULT;
endmodule
`default_nettype wire
