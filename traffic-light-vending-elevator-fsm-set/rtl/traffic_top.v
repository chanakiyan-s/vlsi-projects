// Controller plus monitor. After a fault both roads get flashing red.
`default_nettype none
module traffic_top #(
    parameter ONEHOT = 0, TW = 5,
    parameter T_MAIN_MIN = 6, T_MAIN_MAX = 15, T_SIDE_MIN = 4, T_SIDE_MAX = 10,
    parameter T_YELLOW = 3, T_ALLRED = 2, T_WALK = 5, T_CLEAR = 4
) (
    input  wire       clk, rst_n, tick,
    input  wire       car_main, car_side, ped_btn, emg_main, emg_side, night,
    output wire [2:0] main_o, side_o,
    output wire       walk_o, dont_o, ped_wait_o, fault_o,
    output wire [2:0] cause_o
);
    wire [2:0] m, s;
    wire       w, d;
    reg        blink, tick_q;

    traffic_light #(
        .ONEHOT(ONEHOT), .TW(TW), .T_MAIN_MIN(T_MAIN_MIN), .T_MAIN_MAX(T_MAIN_MAX),
        .T_SIDE_MIN(T_SIDE_MIN), .T_SIDE_MAX(T_SIDE_MAX), .T_YELLOW(T_YELLOW),
        .T_ALLRED(T_ALLRED), .T_WALK(T_WALK), .T_CLEAR(T_CLEAR)
    ) u_ctl (
        .clk(clk), .rst_n(rst_n), .tick(tick), .car_main(car_main), .car_side(car_side),
        .ped_btn(ped_btn), .emg_main(emg_main), .emg_side(emg_side), .night(night),
        .main_o(m), .side_o(s), .walk_o(w), .dont_o(d), .ped_wait_o(ped_wait_o));

    // The lamps are one clock behind the state, so the monitor gets the tick one clock later too.
    // Without this, a full yellow is sometimes counted one tick short.
    conflict_monitor #(.T_YELLOW(T_YELLOW)) u_mon (
        .clk(clk), .rst_n(rst_n), .tick(tick_q), .main_i(m), .side_i(s), .walk_i(w),
        .fault(fault_o), .cause(cause_o));

    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin
            blink  <= 1'b0;
            tick_q <= 1'b0;
        end else begin
            tick_q <= tick;
            if (tick) blink <= !blink;
        end

    assign main_o = fault_o ? {blink, 2'b00} : m;
    assign side_o = fault_o ? {blink, 2'b00} : s;
    assign walk_o = w && !fault_o;
    assign dont_o = d || fault_o;
endmodule
`default_nettype wire
