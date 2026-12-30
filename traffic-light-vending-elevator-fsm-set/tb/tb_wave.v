// Short scenes for the pictures in docs/. Not a test.
`timescale 1ns/1ps
module tb_wave;
    reg clk = 0, rst_n = 0; always #5 clk = ~clk;
    reg tick = 0; integer n = 0;
    always @(posedge clk) begin n <= n + 1; tick <= #1 (n % 4 == 2); end
    // traffic light
    reg car_side = 0, ped_btn = 0; wire [2:0] main_o, side_o; wire walk_o, dont_o;
    traffic_top t (.clk(clk), .rst_n(rst_n), .tick(tick), .car_main(1'b0), .car_side(car_side), .ped_btn(ped_btn), .emg_main(1'b0),
        .emg_side(1'b0), .night(1'b0), .main_o(main_o), .side_o(side_o), .walk_o(walk_o), .dont_o(dont_o), .ped_wait_o(), .fault_o(), .cause_o());
    wire [2:0] state = t.u_ctl.state; wire [4:0] cnt = t.u_ctl.cnt;
    // vending machine
    reg coin_valid = 0, sel_valid = 0, drop = 0, pay_ready = 0, wr = 0; reg [1:0] coin_type = 0; reg [2:0] wa = 0; reg [4:0] wd = 9;
    wire [3:0] motor; wire pay_valid; wire [1:0] pay_type; wire [4:0] credit;
    vending_machine v (.clk(clk), .rst_n(rst_n), .tick(1'b0), .coin_valid(coin_valid), .coin_type(coin_type), .coin_keep(), .coin_return(),
        .sel_valid(sel_valid), .sel_item(2'd2), .cancel(1'b0), .motor(motor), .drop(drop), .pay_valid(pay_valid), .pay_type(pay_type),
        .pay_ready(pay_ready), .credit_o(credit), .msg(), .exact_only(), .svc_wr(wr), .svc_addr(wa), .svc_data(wd), .svc_ready(), .sales(), .box());
    wire [1:0] vstate = v.state;
    // elevator, 4 floors, 8 steps each
    reg [3:0] btn_up = 0, btn_dn = 0, btn_car = 0; integer pos = 0, door = 0;
    wire motor_up, motor_dn, door_open, lamp_up, lamp_dn; wire [1:0] floor; wire [3:0] call_up, call_dn, call_car;
    wire [3:0] sns = (pos % 8 <= 1) ? 4'd1 << (pos / 8) : 4'd0;
    elevator_ctrl #(.N(4), .FW(2), .T_DWELL(2)) e (.clk(clk), .rst_n(rst_n), .tick(tick), .btn_up(btn_up), .btn_dn(btn_dn), .btn_car(btn_car),
        .btn_open(1'b0), .btn_close(1'b0), .obstruct(1'b0), .overload(1'b0), .fire(1'b0), .sns(sns), .door_opened(door == 4), .door_closed(door == 0),
        .motor_up(motor_up), .motor_dn(motor_dn), .door_open(door_open), .floor(floor), .lamp_up(lamp_up), .lamp_dn(lamp_dn),
        .call_up(call_up), .call_dn(call_dn), .call_car(call_car), .fault());
    wire [2:0] estate = e.state;
    always @(posedge clk) if (n % 2) begin
        pos <= #1 pos + motor_up - motor_dn; if (door_open && door < 4) door <= #1 door + 1; if (!door_open && door > 0) door <= #1 door - 1; end
    task go(input integer t); begin while ($time < t) @(posedge clk); #1; end endtask
    initial begin
        $dumpfile("sim/wave.vcd"); $dumpvars(0, tb_wave);
        #12 rst_n = 1;
        go(200); car_side = 1; ped_btn = 1; @(posedge clk); #1; car_side = 0; ped_btn = 0;
        go(1500); repeat (7) begin wr = 1; @(posedge clk); #1; wa = wa + 1; end wr = 0;
        go(1600); coin_valid = 1; coin_type = 2; @(posedge clk); #1; coin_valid = 0;
        go(1650); coin_valid = 1; coin_type = 2; @(posedge clk); #1; coin_valid = 0;
        go(1700); sel_valid = 1; @(posedge clk); #1; sel_valid = 0;
        go(1800); drop = 1; @(posedge clk); #1; drop = 0;
        go(1850); pay_ready = 1;
        go(2050); btn_dn = 4'b0100; btn_up = 4'b0010; btn_car = 4'b1000; @(posedge clk); #1; btn_dn = 0; btn_up = 0; btn_car = 0;
        go(5400); $finish;
    end
endmodule
