// Proof for the elevator with a small building: the car and the door move at any
// speed the solver likes, all buttons are free.
`default_nettype none
module fv_elevator #(parameter N = 3, FW = 2, LIMIT = 2*(N-1), REOPEN = 1) (
    input wire clk, tick, go, dgo, bo, bc, ob, ov, fr, input wire [N-1:0] bu, bd, bk,
    input wire [3:0] start, input wire [1:0] watch_f, watch_k);
    reg run = 0;
    always @(posedge clk) run <= 1;
    localparam TOPP = 4*(N-1) + 1;
    reg  [3:0] pos = 0;                             // 4 steps per floor, level in two of them: the
                                                    // car moves one step more after the motor is told to stop
    reg  [1:0] door = 0;                            // 0 closed ... 2 open
    reg  [1:0] wf = 0, wk = 0;                      // the call that is watched, chosen once
    wire       level = !pos[1];
    wire [N-1:0] sns = level ? ({{N-1{1'b0}}, 1'b1} << pos[3:2]) : 0;
    wire up, dn, op, lu, ld, fault; wire [FW-1:0] fl; wire [N-1:0] cu, cd, cc;
    elevator_ctrl #(.N(N), .FW(FW), .T_DWELL(2), .T_CLOSE(1), .T_HOLD(3), .T_TRAVEL(3)) dut (
        .clk(clk), .rst_n(run), .tick(tick), .btn_up(bu), .btn_dn(bd), .btn_car(bk), .btn_open(bo), .btn_close(bc),
        .obstruct(ob), .overload(ov), .fire(fr), .sns(sns), .door_opened(door == 2), .door_closed(door == 0),
        .motor_up(up), .motor_dn(dn), .door_open(op), .floor(fl), .lamp_up(lu), .lamp_dn(ld),
        .call_up(cu), .call_dn(cd), .call_car(cc), .fault(fault));
    (* hierconn *) wire [2:0] \dut.state ; wire [2:0] st = \dut.state ;
    (* hierconn *) wire \dut.start_open ; wire start_open = \dut.start_open ;
    reg [2:0] cl = 0;                               // fresh door openings since the last arrival
    reg [3:0] pq = 0, age = 0;
    wire hit = wk == 0 ? cu[wf] : wk == 1 ? cd[wf] : cc[wf];
    wire moved = pos != pq, was_level = !pq[1];
    always @(posedge clk) begin
        if (!run) begin
            pos <= start > TOPP ? TOPP : start; pq <= start > TOPP ? TOPP : start;
            wf <= watch_f >= N ? 0 : watch_f; wk <= watch_k;
        end else begin
            pq <= pos;
            if (!hit || wf == fl || (moved && level && !was_level)) cl <= 0;
            else if (start_open && st == 5 && cl != 7) cl <= cl + 1;
            if (go && up && pos != 15) pos <= pos + 1;
            if (go && dn)              pos <= pos - 1;       // 0 - 1 = 15 would be an accident
            if (dgo && op && door != 2)  door <= door + 1;
            if (dgo && !op && door != 0) door <= door - 1;
            // arrivals at any floor while the watched call is lit
            if (!hit) age <= 0; else if (moved && level && !was_level && age != 15) age <= age + 1;
        end
    end
    always @* if (run) begin
`ifdef SAFE
        assert (pos <= TOPP);                       // never leaves the shaft
        assert (!(up && dn));
        assert (!(up || dn) || door == 0);          // moves only with a closed door
        assert (!op || level);                      // opens only at a floor
        assert (door == 0 || level);
        assert (!cu[N-1] && !cd[0]);
        assert (st != 7);                           // the unused state code
`endif
`ifdef FAIR
        assert (age <= LIMIT);                      // no call is passed for ever
`endif
`ifdef LEAVE
        assert (cl <= REOPEN);                      // somebody waits elsewhere: the lift goes there soon
`endif
    end
endmodule
`default_nettype wire
