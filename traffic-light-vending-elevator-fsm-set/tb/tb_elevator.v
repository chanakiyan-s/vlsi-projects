// Self-checking testbench for elevator_ctrl: a building with a car, a door and
// passengers. The passengers know nothing about the RTL. They press buttons, get
// in when the arrow shows their direction, and must arrive.
`timescale 1ns/1ps
module tb_elevator;
    parameter N = 6, FW = 3;
    parameter N_CLOCKS = 300000;
    localparam S = 20, DOOR = 8, NP = 30, SEATS = 8;     // steps per floor, door steps, people
    localparam T_DWELL = 4, T_HOLD = 12, T_TRAVEL = 20, TICK = 8;
    reg clk = 0, rst_n = 1, tick = 0;
    always #5 clk = ~clk;
    reg [N-1:0] btn_up = 0, btn_dn = 0, btn_car = 0;
    reg btn_open = 0, btn_close = 0, obstruct = 0, overload = 0, fire = 0;
    wire motor_up, motor_dn, door_open, lamp_up, lamp_dn, fault;
    wire [N-1:0] call_up, call_dn, call_car; wire [FW-1:0] floor;

    // ---- the building ------------------------------------------------------
    integer pos = 0, door = 0, slow = 0, speed = 1;
    reg     motor_broken = 0, pulled = 0; reg [N-1:0] sns_bad = 0;
    reg  [N-1:0] sns;
    integer z;
    always @* begin
        sns = sns_bad;
        for (z = 0; z < N; z = z + 1) if (pos >= z*S - 2 && pos <= z*S + 2) sns[z] = 1;
    end
    wire door_closed = door == 0 && !pulled, door_opened = door == DOOR;

    elevator_ctrl #(.N(N), .FW(FW), .T_DWELL(T_DWELL), .T_HOLD(T_HOLD), .T_TRAVEL(T_TRAVEL)) dut (
        .clk(clk), .rst_n(rst_n), .tick(tick), .btn_up(btn_up), .btn_dn(btn_dn), .btn_car(btn_car),
        .btn_open(btn_open), .btn_close(btn_close), .obstruct(obstruct), .overload(overload), .fire(fire),
        .sns(sns), .door_opened(door_opened), .door_closed(door_closed), .motor_up(motor_up), .motor_dn(motor_dn),
        .door_open(door_open), .floor(floor), .lamp_up(lamp_up), .lamp_dn(lamp_dn),
        .call_up(call_up), .call_dn(call_dn), .call_car(call_car), .fault(fault));

    integer errors = 0, checks = 0, seed = 3, i, j, q;
    task check(input ok, input [56*8-1:0] what);
        begin
            checks = checks + 1;
            if (!ok) begin
                errors = errors + 1;
                if (errors < 10) $display("ERROR N=%0d t=%0t: %0s (pos %0d door %0d)", N, $time, what, pos, door);
                if ($test$plusargs("stop")) $finish(0);    // used by make bugs
            end
        end
    endtask
    function integer level(input integer p);    // floor number if the car is level, else -1
        level = ((p + 2) % S <= 4) ? (p + 2) / S : -1;
    endfunction

    // ---- the ledger: open calls, kept by the testbench ----------------------
    reg [N-1:0] lu, ld, lc, pu, pd, pc;
    integer age_u [0:31], age_d [0:31], age_c [0:31], max_age;      // floors passed since the call
    integer here, last_dir, was_level, stops, trips;
    reg     was_fault, was_up, was_dn, was_open, any_ahead, any_behind, must_stop;
    reg     expect_run;
    reg     healthy;            // no injected failure at the moment
    task look(input integer f, input integer dir);  // calls ahead of floor f?
        integer x;
        begin
            any_ahead = 0; any_behind = 0;
            for (x = 0; x < N; x = x + 1) if (lu[x] || ld[x] || lc[x]) begin
                if ((x - f) * dir > 0) any_ahead = 1;
                if ((x - f) * dir < 0) any_behind = 1;
            end
        end
    endtask

    // ---- people ---------------------------------------------------------------
    integer from [0:NP-1], to [0:NP-1], st [0:NP-1], born [0:NP-1];   // st 0 away, 1 waiting, 2 aboard
    integer aboard, carried, longest, now, people, t_open;
    integer h_u [0:31], h_d [0:31], h_c [0:31];                        // how long a finger stays on a button
    task finger(input integer kind, input integer f);
        integer n;
        begin
            n = 1 + ($random(seed) & 3);
            case (kind)
                0: if (h_u[f] == 0 && !btn_up[f])  h_u[f] = n;
                1: if (h_d[f] == 0 && !btn_dn[f])  h_d[f] = n;
                2: if (h_c[f] == 0 && !btn_car[f]) h_c[f] = n;
            endcase
        end
    endtask
    task live;                  // one clock in the life of all passengers
        integer p, f;
        begin
            f = level(pos);
            t_open = door_opened ? t_open + 1 : 0;
            for (p = 0; p < NP; p = p + 1) case (st[p])
                0: if (p < people && ($random(seed) & 1023) == 0) begin
                       from[p] = $unsigned($random(seed)) % N;
                       to[p] = ($random(seed) & 1) ? 0 : $unsigned($random(seed)) % N;
                       if (from[p] != to[p]) begin st[p] = 1; born[p] = now; end
                   end
                1: if (door_opened && f == from[p] && (to[p] > from[p] ? lamp_up : lamp_dn) && aboard < SEATS && !fire) begin
                       if (($random(seed) & 3) == 0) begin st[p] = 2; aboard = aboard + 1; finger(2, to[p]); end
                   end else if (!(to[p] > from[p] ? lu[from[p]] : ld[from[p]]) && !(door_open && f == from[p]) && ($random(seed) & 15) == 0)
                       finger(to[p] > from[p] ? 0 : 1, from[p]);
                2: if (door_opened && (f == to[p] || fire)) begin
                       if (($random(seed) & 1) == 0 || t_open > 4) begin        // out within 5 clocks
                           st[p] = 0; aboard = aboard - 1;
                           if (!fire) begin
                               carried = carried + 1;
                               if (now - born[p] > longest) longest = now - born[p];
                           end
                       end
                   end else if (!lc[to[p]] && ($random(seed) & 7) == 0) finger(2, to[p]);
            endcase
        end
    endtask

    // ---- one clock: checks, plant, ledger -----------------------------------
    reg people_on; reg [N-1:0] stuck_u, stuck_c;
    task clock;
        integer p;
        begin
            now = now + 1;
            tick = (now % TICK) == 0;
            for (p = 0; p < N; p = p + 1) begin
                btn_up[p]  = h_u[p] > 0 || stuck_u[p]; if (h_u[p] > 0) h_u[p] = h_u[p] - 1;
                btn_dn[p]  = h_d[p] > 0;               if (h_d[p] > 0) h_d[p] = h_d[p] - 1;
                btn_car[p] = h_c[p] > 0 || stuck_c[p]; if (h_c[p] > 0) h_c[p] = h_c[p] - 1;
            end
            was_up = motor_up; was_dn = motor_dn; was_open = door_open; was_level = level(pos); was_fault = fault;
            // calls as they stand when the controller decides
            look(here, last_dir);
            #1;
            check(!(motor_up && motor_dn), "both motor directions");
            check(!((motor_up || motor_dn) && !door_closed), "motor runs with an open door");
            check(!(door_open && level(pos) < 0), "door opens between floors");
            check(!(door_open && (motor_up || motor_dn)), "door command while the motor runs");
            check(!(lamp_up && lamp_dn), "both arrows");
            if (healthy) check(!fault, "fault without a reason");
            if (motor_up || motor_dn) begin
                for (p = 0; p < NP; p = p + 1) if (st[p] == 2 && !fire && dut.up == motor_up && !recall_run)
                    check((to[p] > from[p]) == motor_up, "a passenger is carried in the wrong direction");
            end
            @(posedge clk); #1;
            // the ledger learns the new presses, except in fire mode, homing or fault
            lu = lu | (btn_up & ~pu); ld = ld | (btn_dn & ~pd); lc = lc | (btn_car & ~pc);
            lu[N-1] = 0; ld[0] = 0;
            pu = btn_up; pd = btn_dn; pc = btn_car;
            if (fire || homing || was_fault) begin lu = 0; ld = 0; lc = 0; end
            homing = dut.state == 0;
            if (door_open && !fire) begin
                here = level(pos); lc[here] = 0;
                if (lamp_up) lu[here] = 0; if (lamp_dn) ld[here] = 0;
                check(lamp_up || lamp_dn, "arrow missing while the door is open");
            end
            check(call_up === lu && call_dn === ld && call_car === lc, "call lamps differ from the ledger");
            if (fire && door_open && !was_open)
                check(level(pos) == 0 || obstruct || overload || pulled, "fire: door opened on the way");
            // motor start: is the direction right? (rule: go on while there are calls ahead)
            if ((motor_up || motor_dn) && !(was_up || was_dn) && !fire && !homing && healthy && !recall_run) begin
                p = motor_up ? 1 : -1;
                if (p != last_dir) check(!any_ahead, "turned round although there are calls ahead");
                look(here, p); check(any_ahead, "started without a call ahead");
                last_dir = p;
            end
            if (door_open) last_dir = lamp_up ? 1 : lamp_dn ? -1 : last_dir;
            // stop at a floor exactly when there is a reason
            if (expect_run && !fire && healthy) begin
                check((motor_up || motor_dn) == !must_stop, must_stop ? "passed a floor with a call" : "stopped without a reason");
                if (must_stop) stops = stops + 1;
            end
            expect_run = 0;
            // the car and the door move
            slow = slow + 1;
            if (slow >= speed) begin
                slow = 0;
                if (!motor_broken) pos = pos + (motor_up ? 1 : 0) - (motor_dn ? 1 : 0);
                if (door_open) begin if (door < DOOR) door = door + 1; end
                else if (door > 0 && !(obstruct && door < 5)) door = door - 1;     // blocked by a person
            end
            check(pos >= -2 && pos <= (N-1)*S + 2, "car left the shaft");
            // arrival at a new floor
            if (level(pos) >= 0 && was_level < 0) begin
                here = level(pos); trips = trips + 1;
                for (p = 0; p < N; p = p + 1) begin
                    age_u[p] = lu[p] ? age_u[p] + 1 : 0; age_d[p] = ld[p] ? age_d[p] + 1 : 0; age_c[p] = lc[p] ? age_c[p] + 1 : 0;
                    if (age_u[p] > max_age) max_age = age_u[p];
                    if (age_d[p] > max_age) max_age = age_d[p];
                    if (age_c[p] > max_age) max_age = age_c[p];
                end
                if (motor_up || motor_dn) begin
                    p = motor_up ? 1 : -1; look(here, p);
                    must_stop = lc[here] || (motor_up ? lu[here] : ld[here]) || !any_ahead;
                    expect_run = !homing; recall_run = 0;
                end
            end
            for (p = 0; p < N; p = p + 1) begin
                if (!lu[p]) age_u[p] = 0; if (!ld[p]) age_d[p] = 0; if (!lc[p]) age_c[p] = 0;
            end
            if (fire) recall_run = 1;           // after a recall the car may finish its way first
            if (door_open) recall_run = 0;
            check(max_age <= 2*(N-1), "a call was passed too often");
            if (people_on) live;
        end
    endtask
    reg homing, recall_run;

    task reset(input integer p, input integer d);   // start anywhere in the shaft
        integer x;
        begin
            {btn_up, btn_dn, btn_car, btn_open, btn_close, obstruct, overload, fire, pulled, motor_broken, sns_bad} = 0;
            stuck_u = 0; stuck_c = 0; pos = p; door = d; people_on = 0; aboard = 0;
            for (x = 0; x < NP; x = x + 1) st[x] = 0;
            for (x = 0; x < 32; x = x + 1) begin h_u[x] = 0; h_d[x] = 0; h_c[x] = 0; age_u[x] = 0; age_d[x] = 0; age_c[x] = 0; end
            lu = 0; ld = 0; lc = 0; pu = 0; pd = 0; pc = 0; homing = 1; recall_run = 0; expect_run = 0; healthy = 1;
            here = 0; last_dir = -1; max_age = 0;
            rst_n = 1; #1; rst_n = 0; #1; check(!motor_up && !(door_open), "outputs in reset");
            @(posedge clk); #1; rst_n = 1;
            x = 0; while (homing && x < 2000) begin clock; x = x + 1; end
            check(!homing && level(pos) == (p + 2) / S, "homing"); here = level(pos);
        end
    endtask
    task run(input integer n); integer x; for (x = 0; x < n; x = x + 1) clock; endtask
    task until_open(input integer f, input integer limit, input [56*8-1:0] what);
        integer x;
        begin
            x = 0; while (!(door_opened && level(pos) == f) && x < limit) begin clock; x = x + 1; end
            check(door_opened && level(pos) == f, what);
        end
    endtask
    task until_quiet(input integer limit);
        integer x;
        begin
            run(6); x = 0; while ((lu != 0 || ld != 0 || lc != 0 || door != 0 || door_open || motor_up || motor_dn) && x < limit) begin clock; x = x + 1; end
            check(x < limit, "lift never comes to rest"); run(3);
        end
    endtask

    initial begin
        if ($value$plusargs("seed=%d", seed)) ;
        carried = 0; longest = 0; t_open = 0; now = 0; stops = 0; trips = 0; people = NP; q = 0;
        if ($test$plusargs("vcd")) begin $dumpfile("sim/elevator.vcd"); $dumpvars(0, tb_elevator); end
        // 1. Homing from every position in the shaft, also with an open door
        for (i = 0; i <= (N-1)*S; i = i + 3) reset(i, (level(i) >= 0) ? i % 9 : 0);
        // 2. Dwell time: open for T_DWELL ticks after the door is open
        reset(0, 0); finger(2, N-1); until_open(N-1, 5000, "car call to the top");
        for (i = 0; door_open && i < 1000; i = i + 1) clock;
        check(i > (T_DWELL-1)*TICK && i <= (T_DWELL+1)*TICK + 2, "dwell time"); until_quiet(5000);
        // "up" on the top floor and "down" on the ground floor do not exist
        h_u[N-1] = 2; h_d[0] = 2; run(20); check(!door_open && !motor_dn && !motor_up, "impossible buttons");
        // 3. Light barrier and overload hold the door for any time; a finger on the button does not
        finger(2, N-1); until_open(N-1, 5000, "open at the top"); obstruct = 1; run(3000); check(door_open, "light barrier must hold the door"); obstruct = 0;
        until_quiet(500);
        finger(2, N-1); until_open(N-1, 5000, "open at the top"); overload = 1; run(3000); check(door_open, "overload must hold the door"); overload = 0; until_quiet(500);
        stuck_c[N-1] = 1; stuck_u[1 % (N-1)] = 1; run(200); finger(2, 0); until_open(0, 6000, "stuck buttons block the lift");
        stuck_c = 0; stuck_u = 0; until_quiet(5000);
        // many presses in a row keep the door only for T_HOLD ticks
        finger(2, 0); finger(2, N-1);
        until_open(0, 500, "open at 0"); j = 0;
        while (level(pos) == 0 && j < 2000) begin btn_open = j[1]; clock; j = j + 1; end
        btn_open = 0; check(j < (T_HOLD + T_DWELL + 4) * TICK + 60, "tapping a button keeps the lift"); until_quiet(5000);
        // a call for this floor in the very clock in which the door gives up waiting: it must be kept
        for (q = 0; q < 2; q = q + 1) begin
            finger(2, 0); until_open(0, 5000, "back at 0"); finger(2, N-1); j = 0;
            while (level(pos) == 0 && j < 2000) begin if (door_open) stuck_c[0] = j[0] ^ q[0]; clock; j = j + 1; end
            stuck_c = 0; check(lc[0] || level(pos) != 0, "the late call is lost"); until_quiet(5000);
        end
        // obstruction while closing reopens the door; the close button shortens the stop
        finger(2, 0); until_quiet(9000); finger(2, 0); until_open(0, 100, "open button of this floor");
        while (door_open) clock; clock; clock; obstruct = 1; clock; clock; check(door_open, "door must reopen"); run(30); obstruct = 0;
        btn_close = 1; run(TICK); check(door_open, "the close button must leave people time to get out");
        run(TICK + 2); check(!door_open, "close button"); btn_close = 0; until_quiet(500);
        btn_open = 1; run(10); check(door_open, "open button at rest"); btn_open = 0; until_quiet(1000);
        // 4. Order of a round trip, written by hand: car goes 0 -> up calls -> top -> down call
        if (N >= 5) begin
            finger(0, 1); finger(1, 2); finger(2, 3);
            until_open(1, 2000, "first 1 (up)"); check(lamp_up, "arrow up at 1");
            until_open(3, 2000, "then 3 (car), 2 wants to go down");
            check(ld[2], "floor 2 still waits");
            until_open(2, 2000, "then 2 (down)"); check(lamp_dn, "arrow down at 2"); until_quiet(5000);
        end
        // 5. Fire recall from many positions of a busy lift
        for (j = 0; j < 40; j = j + 1) begin
            reset(0, 0); people_on = 1; run(1500 + 37 * j);
            fire = 1; until_open(0, 4000, "fire recall to floor 0");
            run(600); check(door_opened && level(pos) == 0 && lu == 0 && ld == 0 && lc == 0, "stay at 0 with the door open");
            check(aboard == 0, "people still inside"); fire = 0; run(3000);
        end
        // fire in every clock around the arrival at floor 1: the door must stay closed there
        for (j = 0; j < 45; j = j + 1) begin
            reset(0, 0); if (j[0]) finger(0, N > 2 ? 1 : 0); finger(2, 1); run(j); fire = 1;
            until_open(0, 1000, "fire recall to floor 0"); fire = 0; until_quiet(3000);
        end
        // 6. Failures: the motor must stop and stay off
        for (j = 0; j < 4; j = j + 1) begin
            reset(0, 0); finger(2, N-1); while (level(pos) >= 0) clock; run(3);
            healthy = 0;
            case (j)
                0: begin motor_broken = 1; run((T_TRAVEL + 1) * TICK + 10); end
                1: begin pulled = 1; #1; check(!motor_up, "door contact must cut the motor at once"); run(2); pulled = 0; end
                2: begin sns_bad = 3; run(2); sns_bad = 0; end
                3: begin if (N > 2) begin sns_bad = 1 << (N-1); run(2); end else begin motor_broken = 1; run(200); end sns_bad = 0; end
            endcase
            motor_broken = 0; check(fault, "fault not detected"); q = pos; finger(2, 0); finger(0, 0); run(500);
            check(fault && pos == q && !door_open, "must stay stopped after a fault");
        end
        q = 40;
        // 7. A long day with people, changing speed, crowds and children at the buttons
        reset(0, 0); people_on = 1;
        for (i = 0; i < N_CLOCKS; i = i + 1) begin
            if (i % 5000 == 0) begin speed = 1 + ($random(seed) & 1); people = ($random(seed) & 1) ? NP : 2 + ($random(seed) & 3); end
            obstruct = door_open && (obstruct ? ($random(seed) & 7) != 0 : ($random(seed) & 255) == 0) || (!door_open && door > 5 && ($random(seed) & 255) == 0);
            btn_open  = ($random(seed) & 511) == 0; btn_close = ($random(seed) & 255) == 0;
            overload  = door_open && aboard == SEATS && ($random(seed) & 31) == 0;
            if (i >= N_CLOCKS - 40000) people = 0;          // evening: everybody must get home
            clock;
        end
        j = 0; for (i = 0; i < NP; i = i + 1) if (st[i] != 0) j = j + 1;
        check(j == 0, "somebody never arrived");
        until_quiet(2000);
        $display("  N=%0d: %0d passengers carried, %0d floors passed, %0d stops checked, longest trip %0d ticks, a call was passed by at most %0d floor arrivals (limit %0d)",
                 N, carried, trips, stops, longest / TICK, max_age, 2*(N-1));
        check(carried > 500, "random test too weak");
        if (errors == 0) $display("PASSED elevator N=%0d: %0d checks, 0 errors", N, checks);
        else             $display("FAILED elevator N=%0d: %0d errors in %0d checks", N, errors, checks);
        $finish;
    end
endmodule
